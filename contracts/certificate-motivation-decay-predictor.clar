;; Certificate Motivation Decay Predictor
;; Maps the enthusiasm curve from enrollment high to module 3 procrastination plateau

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-params (err u103))
(define-constant err-insufficient-funds (err u104))

;; Maximum motivation score (100%)
(define-constant max-motivation u100)

;; Decay rate per day (2% daily motivation decay)
(define-constant daily-decay-rate u2)

;; Milestone bonuses
(define-constant milestone-10-bonus u5)
(define-constant milestone-25-bonus u10)
(define-constant milestone-50-bonus u15)
(define-constant milestone-75-bonus u20)
(define-constant milestone-complete-bonus u30)

;; Data Variables
(define-data-var next-course-id uint u1)
(define-data-var next-enrollment-id uint u1)

;; Data Maps

;; Course information
(define-map courses
  { course-id: uint }
  {
    title: (string-ascii 100),
    instructor: (string-ascii 50),
    total-modules: uint,
    estimated-hours: uint,
    created-at: uint,
    active: bool
  }
)

;; Student enrollments with motivation tracking
(define-map enrollments
  { enrollment-id: uint }
  {
    course-id: uint,
    student: principal,
    initial-motivation: uint,
    current-motivation: uint,
    progress-percentage: uint,
    modules-completed: uint,
    enrollment-date: uint,
    last-activity: uint,
    total-study-hours: uint,
    plateau-warnings: uint
  }
)

;; Course progress milestones
(define-map milestones
  { enrollment-id: uint, milestone: uint }
  {
    achieved: bool,
    achievement-date: uint,
    motivation-boost: uint
  }
)

;; Student activity log
(define-map activity-log
  { enrollment-id: uint, activity-id: uint }
  {
    activity-type: (string-ascii 20),
    timestamp: uint,
    motivation-impact: int,
    notes: (string-ascii 200)
  }
)

;; Lookup maps
(define-map student-enrollments
  { student: principal, course-id: uint }
  { enrollment-id: uint }
)

;; Private Functions

;; Calculate motivation decay based on time elapsed
(define-private (calculate-motivation-decay (days-elapsed uint) (initial-motivation uint))
  (let (
    (total-decay (* days-elapsed daily-decay-rate))
    (remaining-motivation (if (> total-decay initial-motivation)
                             u0
                             (- initial-motivation total-decay)))
  )
    remaining-motivation
  )
)

;; Calculate days between timestamps
(define-private (days-between (start uint) (end uint))
  (/ (- end start) u86400) ;; 86400 seconds in a day
)

;; Determine if student has hit procrastination plateau
(define-private (is-plateau (enrollment-id uint))
  (match (map-get? enrollments { enrollment-id: enrollment-id })
    enrollment-data
    (let (
      (days-since-activity (days-between (get last-activity enrollment-data) stacks-block-height))
      (progress (get progress-percentage enrollment-data))
    )
      (and (> days-since-activity u7) (< progress u50)) ;; No activity for 7+ days and less than 50% progress
    )
    false
  )
)

;; Calculate milestone bonus
(define-private (get-milestone-bonus (progress uint))
  (if (>= progress u100)
    milestone-complete-bonus
    (if (>= progress u75)
      milestone-75-bonus
      (if (>= progress u50)
        milestone-50-bonus
        (if (>= progress u25)
          milestone-25-bonus
          (if (>= progress u10)
            milestone-10-bonus
            u0
          )
        )
      )
    )
  )
)

;; Public Functions

;; Create a new course
(define-public (create-course (title (string-ascii 100)) (instructor (string-ascii 50)) (total-modules uint) (estimated-hours uint))
  (let (
    (course-id (var-get next-course-id))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> total-modules u0) err-invalid-params)
    (asserts! (> estimated-hours u0) err-invalid-params)
    
    (map-set courses
      { course-id: course-id }
      {
        title: title,
        instructor: instructor,
        total-modules: total-modules,
        estimated-hours: estimated-hours,
        created-at: stacks-block-height,
        active: true
      }
    )
    
    (var-set next-course-id (+ course-id u1))
    (ok course-id)
  )
)

;; Enroll in a course with initial motivation score
(define-public (enroll-in-course (course-id uint) (initial-motivation uint))
  (let (
    (enrollment-id (var-get next-enrollment-id))
    (student tx-sender)
  )
    (asserts! (<= initial-motivation max-motivation) err-invalid-params)
    (asserts! (> initial-motivation u0) err-invalid-params)
    (asserts! (is-some (map-get? courses { course-id: course-id })) err-not-found)
    (asserts! (is-none (map-get? student-enrollments { student: student, course-id: course-id })) err-already-exists)
    
    ;; Create enrollment record
    (map-set enrollments
      { enrollment-id: enrollment-id }
      {
        course-id: course-id,
        student: student,
        initial-motivation: initial-motivation,
        current-motivation: initial-motivation,
        progress-percentage: u0,
        modules-completed: u0,
        enrollment-date: stacks-block-height,
        last-activity: stacks-block-height,
        total-study-hours: u0,
        plateau-warnings: u0
      }
    )
    
    ;; Create lookup entry
    (map-set student-enrollments
      { student: student, course-id: course-id }
      { enrollment-id: enrollment-id }
    )
    
    (var-set next-enrollment-id (+ enrollment-id u1))
    (ok enrollment-id)
  )
)

;; Update progress and recalculate motivation
(define-public (update-progress (course-id uint) (progress-percentage uint) (modules-completed uint) (study-hours uint))
  (let (
    (student tx-sender)
    (lookup-result (map-get? student-enrollments { student: student, course-id: course-id }))
  )
    (asserts! (<= progress-percentage u100) err-invalid-params)
    (asserts! (is-some lookup-result) err-not-found)
    
    (match lookup-result
      lookup-data
      (let (
        (enrollment-id (get enrollment-id lookup-data))
        (enrollment-result (map-get? enrollments { enrollment-id: enrollment-id }))
      )
        (match enrollment-result
          enrollment-data
          (let (
            (days-since-enrollment (days-between (get enrollment-date enrollment-data) stacks-block-height))
            (decayed-motivation (calculate-motivation-decay days-since-enrollment (get initial-motivation enrollment-data)))
            (milestone-bonus (get-milestone-bonus progress-percentage))
            (new-motivation (if (> (+ decayed-motivation milestone-bonus) max-motivation) max-motivation (+ decayed-motivation milestone-bonus)))
          )
            ;; Update enrollment with new progress and motivation
            (map-set enrollments
              { enrollment-id: enrollment-id }
              (merge enrollment-data {
                current-motivation: new-motivation,
                progress-percentage: progress-percentage,
                modules-completed: modules-completed,
                last-activity: stacks-block-height,
                total-study-hours: (+ (get total-study-hours enrollment-data) study-hours)
              })
            )
            
            ;; Record milestone if achieved
            (if (and (>= progress-percentage u10) (< (get progress-percentage enrollment-data) u10))
              (map-set milestones
                { enrollment-id: enrollment-id, milestone: u10 }
                {
                  achieved: true,
                  achievement-date: stacks-block-height,
                  motivation-boost: milestone-10-bonus
                }
              )
              true
            )
            
            (ok new-motivation)
          )
          err-not-found
        )
      )
      err-not-found
    )
  )
)

;; Get current motivation score
(define-read-only (get-motivation-score (course-id uint) (student principal))
  (match (map-get? student-enrollments { student: student, course-id: course-id })
    lookup-data
    (match (map-get? enrollments { enrollment-id: (get enrollment-id lookup-data) })
      enrollment-data
      (let (
        (days-since-enrollment (days-between (get enrollment-date enrollment-data) stacks-block-height))
        (current-motivation (calculate-motivation-decay days-since-enrollment (get initial-motivation enrollment-data)))
      )
        (ok current-motivation)
      )
      err-not-found
    )
    err-not-found
  )
)

;; Get enrollment details
(define-read-only (get-enrollment-details (course-id uint) (student principal))
  (match (map-get? student-enrollments { student: student, course-id: course-id })
    lookup-data
    (map-get? enrollments { enrollment-id: (get enrollment-id lookup-data) })
    none
  )
)

;; Check if student is in procrastination plateau
(define-read-only (check-plateau-status (course-id uint) (student principal))
  (match (map-get? student-enrollments { student: student, course-id: course-id })
    lookup-data
    (ok (is-plateau (get enrollment-id lookup-data)))
    err-not-found
  )
)

;; Get course information
(define-read-only (get-course-info (course-id uint))
  (map-get? courses { course-id: course-id })
)
