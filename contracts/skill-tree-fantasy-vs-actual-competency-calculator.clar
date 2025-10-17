;; Skill Tree Fantasy vs Actual Competency Calculator
;; Measures the gap between course syllabus promises and real-world applicable knowledge retention

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-params (err u203))
(define-constant err-unauthorized (err u204))

;; Maximum competency score (100%)
(define-constant max-competency u100)

;; Skill categories
(define-constant category-technical u1)
(define-constant category-soft-skills u2)
(define-constant category-domain-knowledge u3)
(define-constant category-practical u4)
(define-constant category-theoretical u5)

;; Reality check multipliers (how much of promised skill actually transfers)
(define-constant beginner-reality-multiplier u40)   ;; 40% transfer rate
(define-constant intermediate-reality-multiplier u60) ;; 60% transfer rate  
(define-constant advanced-reality-multiplier u80)   ;; 80% transfer rate

;; Data Variables
(define-data-var next-course-id uint u1)
(define-data-var next-skill-id uint u1)
(define-data-var next-assessment-id uint u1)

;; Data Maps

;; Course skill promises vs reality tracking
(define-map course-promises
  { course-id: uint }
  {
    course-title: (string-ascii 100),
    instructor: (string-ascii 50),
    total-promised-skills: uint,
    difficulty-level: uint,
    created-at: uint,
    active: bool
  }
)

;; Individual skill definitions and promises
(define-map skill-definitions
  { skill-id: uint }
  {
    course-id: uint,
    skill-name: (string-ascii 80),
    category: uint,
    promised-competency: uint,
    estimated-mastery-hours: uint,
    prerequisites: (list 10 uint),
    real-world-applicability: uint
  }
)

;; Student skill assessments and actual competency
(define-map student-competencies
  { student: principal, skill-id: uint }
  {
    promised-level: uint,
    actual-level: uint,
    self-assessed: uint,
    peer-assessed: uint,
    industry-tested: uint,
    hours-practiced: uint,
    last-assessed: uint,
    competency-gap: int
  }
)

;; Course completion vs competency correlation
(define-map course-completions
  { student: principal, course-id: uint }
  {
    completion-percentage: uint,
    total-skills-promised: uint,
    skills-actually-acquired: uint,
    fantasy-vs-reality-score: int,
    completion-date: uint,
    post-course-assessment-score: uint
  }
)

;; Real-world skill verification attempts
(define-map skill-verifications
  { assessment-id: uint }
  {
    student: principal,
    skill-id: uint,
    verification-type: (string-ascii 30),
    attempted-at: uint,
    success-rate: uint,
    feedback: (string-ascii 200),
    verified-by: principal
  }
)

;; Industry skill demand tracking
(define-map skill-market-demand
  { skill-id: uint }
  {
    demand-score: uint,
    average-salary-boost: uint,
    job-postings-mentioning: uint,
    actual-hiring-rate: uint,
    skill-shelf-life: uint
  }
)

;; Lookup maps for efficient querying
(define-map student-course-skills
  { student: principal, course-id: uint }
  { skill-ids: (list 50 uint) }
)

;; Private Functions

;; Calculate competency gap between promise and reality
(define-private (calculate-competency-gap (promised uint) (actual uint))
  (- (to-int actual) (to-int promised))
)

;; Apply reality multiplier based on course difficulty
(define-private (apply-reality-check (promised-competency uint) (difficulty-level uint))
  (let (
    (multiplier (if (is-eq difficulty-level u1)
                  beginner-reality-multiplier
                  (if (is-eq difficulty-level u2)
                    intermediate-reality-multiplier
                    advanced-reality-multiplier)))
  )
    (/ (* promised-competency multiplier) u100)
  )
)

;; Calculate fantasy vs reality score
(define-private (calculate-fantasy-score (total-promised uint) (total-actual uint))
  (if (is-eq total-promised u0)
    0
    (- (to-int total-actual) (to-int total-promised))
  )
)

;; Validate skill category
(define-private (is-valid-category (category uint))
  (and (>= category u1) (<= category u5))
)

;; Calculate weighted competency score
(define-private (calculate-weighted-score (self-score uint) (peer-score uint) (industry-score uint))
  (+ (/ (* self-score u20) u100)     ;; Self-assessment: 20% weight
     (/ (* peer-score u30) u100)     ;; Peer assessment: 30% weight 
     (/ (* industry-score u50) u100)) ;; Industry test: 50% weight
)

;; Public Functions

;; Create a new course with skill promises
(define-public (create-course-promises (course-title (string-ascii 100)) (instructor (string-ascii 50)) (difficulty-level uint))
  (let (
    (course-id (var-get next-course-id))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (>= difficulty-level u1) (<= difficulty-level u3)) err-invalid-params)
    
    (map-set course-promises
      { course-id: course-id }
      {
        course-title: course-title,
        instructor: instructor,
        total-promised-skills: u0,
        difficulty-level: difficulty-level,
        created-at: stacks-block-height,
        active: true
      }
    )
    
    (var-set next-course-id (+ course-id u1))
    (ok course-id)
  )
)

;; Add a skill promise to a course
(define-public (add-skill-promise (course-id uint) (skill-name (string-ascii 80)) (category uint) (promised-competency uint) (mastery-hours uint) (applicability uint))
  (let (
    (skill-id (var-get next-skill-id))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? course-promises { course-id: course-id })) err-not-found)
    (asserts! (is-valid-category category) err-invalid-params)
    (asserts! (<= promised-competency max-competency) err-invalid-params)
    (asserts! (<= applicability max-competency) err-invalid-params)
    
    ;; Add skill definition
    (map-set skill-definitions
      { skill-id: skill-id }
      {
        course-id: course-id,
        skill-name: skill-name,
        category: category,
        promised-competency: promised-competency,
        estimated-mastery-hours: mastery-hours,
        prerequisites: (list),
        real-world-applicability: applicability
      }
    )
    
    ;; Update course total skills count
    (match (map-get? course-promises { course-id: course-id })
      course-data
      (map-set course-promises
        { course-id: course-id }
        (merge course-data { total-promised-skills: (+ (get total-promised-skills course-data) u1) })
      )
      false
    )
    
    (var-set next-skill-id (+ skill-id u1))
    (ok skill-id)
  )
)

;; Student self-assessment of skill competency
(define-public (assess-skill-competency (skill-id uint) (self-assessed-level uint) (hours-practiced uint))
  (let (
    (student tx-sender)
    (skill-data (unwrap! (map-get? skill-definitions { skill-id: skill-id }) err-not-found))
    (promised-level (get promised-competency skill-data))
  )
    (asserts! (<= self-assessed-level max-competency) err-invalid-params)
    
    ;; Calculate reality-adjusted expectation
    (let (
      (course-data (unwrap! (map-get? course-promises { course-id: (get course-id skill-data) }) err-not-found))
      (realistic-expectation (apply-reality-check promised-level (get difficulty-level course-data)))
      (competency-gap (calculate-competency-gap realistic-expectation self-assessed-level))
    )
      ;; Record student competency assessment
      (map-set student-competencies
        { student: student, skill-id: skill-id }
        {
          promised-level: promised-level,
          actual-level: self-assessed-level,
          self-assessed: self-assessed-level,
          peer-assessed: u0,
          industry-tested: u0,
          hours-practiced: hours-practiced,
          last-assessed: stacks-block-height,
          competency-gap: competency-gap
        }
      )
      
      (ok competency-gap)
    )
  )
)

;; Peer assessment of student skill
(define-public (peer-assess-skill (student principal) (skill-id uint) (peer-score uint))
  (let (
    (assessor tx-sender)
    (existing-assessment (map-get? student-competencies { student: student, skill-id: skill-id }))
  )
    (asserts! (<= peer-score max-competency) err-invalid-params)
    (asserts! (not (is-eq assessor student)) err-unauthorized)
    (asserts! (is-some existing-assessment) err-not-found)
    
    (match existing-assessment
      assessment-data
      (let (
        (updated-data (merge assessment-data { peer-assessed: peer-score }))
        (weighted-score (calculate-weighted-score 
                          (get self-assessed updated-data)
                          peer-score
                          (get industry-tested updated-data)))
      )
        (map-set student-competencies
          { student: student, skill-id: skill-id }
          (merge updated-data { actual-level: weighted-score })
        )
        
        (ok weighted-score)
      )
      err-not-found
    )
  )
)

;; Industry-standard skill verification
(define-public (verify-skill-industry (student principal) (skill-id uint) (verification-type (string-ascii 30)) (success-rate uint) (feedback (string-ascii 200)))
  (let (
    (assessment-id (var-get next-assessment-id))
    (verifier tx-sender)
  )
    (asserts! (<= success-rate max-competency) err-invalid-params)
    (asserts! (not (is-eq verifier student)) err-unauthorized)
    
    ;; Record verification attempt
    (map-set skill-verifications
      { assessment-id: assessment-id }
      {
        student: student,
        skill-id: skill-id,
        verification-type: verification-type,
        attempted-at: stacks-block-height,
        success-rate: success-rate,
        feedback: feedback,
        verified-by: verifier
      }
    )
    
    ;; Update student competency with industry test score
    (match (map-get? student-competencies { student: student, skill-id: skill-id })
      assessment-data
      (let (
        (updated-data (merge assessment-data { industry-tested: success-rate }))
        (final-score (calculate-weighted-score
                      (get self-assessed updated-data)
                      (get peer-assessed updated-data)
                      success-rate))
        (skill-data (unwrap! (map-get? skill-definitions { skill-id: skill-id }) err-not-found))
        (new-gap (calculate-competency-gap (get promised-competency skill-data) final-score))
      )
        (map-set student-competencies
          { student: student, skill-id: skill-id }
          (merge updated-data {
            actual-level: final-score,
            competency-gap: new-gap,
            last-assessed: stacks-block-height
          })
        )
        
        (var-set next-assessment-id (+ assessment-id u1))
        (ok final-score)
      )
      err-not-found
    )
  )
)

;; Calculate overall course fantasy vs reality score
(define-public (calculate-course-reality-gap (course-id uint))
  (let (
    (student tx-sender)
    (course-data (unwrap! (map-get? course-promises { course-id: course-id }) err-not-found))
  )
    ;; This is a simplified version - in practice, you'd iterate through all skills
    ;; For this demo, we'll calculate based on available data
    (match (map-get? course-completions { student: student, course-id: course-id })
      completion-data
      (ok (get fantasy-vs-reality-score completion-data))
      (begin
        ;; Create initial completion record
        (map-set course-completions
          { student: student, course-id: course-id }
          {
            completion-percentage: u0,
            total-skills-promised: (get total-promised-skills course-data),
            skills-actually-acquired: u0,
            fantasy-vs-reality-score: 0,
            completion-date: u0,
            post-course-assessment-score: u0
          }
        )
        (ok 0)
      )
    )
  )
)

;; Read-only functions

;; Get skill competency details
(define-read-only (get-skill-competency (student principal) (skill-id uint))
  (map-get? student-competencies { student: student, skill-id: skill-id })
)

;; Get course promise details
(define-read-only (get-course-promises (course-id uint))
  (map-get? course-promises { course-id: course-id })
)

;; Get skill definition
(define-read-only (get-skill-definition (skill-id uint))
  (map-get? skill-definitions { skill-id: skill-id })
)

;; Calculate total competency gap for a student across all skills
(define-read-only (get-student-total-gap (student principal) (course-id uint))
  (match (map-get? course-completions { student: student, course-id: course-id })
    completion-data
    (some (get fantasy-vs-reality-score completion-data))
    none
  )
)
