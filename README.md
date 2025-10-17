# Udemy Purchase vs Progress Tracker

Transforms black Friday education deals into accurate forecasts of abandoned progress bars and expired course access guilt.

## Overview

The Udemy Purchase vs Progress Tracker is a blockchain-based system built on the Stacks network using Clarity smart contracts. This project humorously yet effectively tracks the gap between educational purchases and actual learning progress, providing insights into learning behavior patterns and course completion rates.

## Features

### Core Functionality
- **Certificate Motivation Decay Predictor**: Maps the enthusiasm curve from enrollment high to module 3 procrastination plateau
- **Skill Tree Fantasy vs Reality Calculator**: Measures the gap between course syllabus promises and real-world applicable knowledge retention
- **Progress Tracking**: Monitor course completion rates and learning milestones
- **Motivation Analytics**: Track enthusiasm decay patterns over time
- **Achievement System**: Reward actual progress vs. purchase intentions

### Smart Contracts

#### 1. Certificate Motivation Decay Predictor (`certificate-motivation-decay-predictor.clar`)
This contract implements a sophisticated model to predict the decay of initial learning motivation over time. It tracks:
- Initial enrollment enthusiasm scores
- Time-based decay functions
- Milestone achievement rates
- Procrastination plateau detection

#### 2. Skill Tree Fantasy vs Actual Competency Calculator (`skill-tree-fantasy-vs-actual-competency-calculator.clar`)
This contract measures and analyzes the gap between promised course outcomes and actual skill acquisition. Features include:
- Course syllabus promise tracking
- Real-world skill assessment
- Knowledge retention metrics
- Competency gap analysis

## Technical Stack

- **Blockchain**: Stacks Network
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet Test Suite
- **Language**: TypeScript for tests

## Project Structure

```
Udemy-Purchase-vs-Progress-Tracker/
├── contracts/
│   ├── certificate-motivation-decay-predictor.clar
│   └── skill-tree-fantasy-vs-actual-competency-calculator.clar
├── tests/
│   ├── certificate-motivation-decay-predictor_test.ts
│   └── skill-tree-fantasy-vs-actual-competency-calculator_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) - For running tests
- [Git](https://git-scm.com/) - Version control

### Installation

1. Clone the repository:
```bash
git clone https://github.com/muhammadkolo827-spec/Udemy-Purchase-vs-Progress-Tracker.git
cd Udemy-Purchase-vs-Progress-Tracker
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## Usage

### Deploying Contracts

1. **Local Development**:
```bash
clarinet console
```

2. **Testnet Deployment**:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. **Mainnet Deployment**:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

### Contract Interactions

#### Certificate Motivation Decay Predictor

```clarity
;; Register a new course enrollment
(contract-call? .certificate-motivation-decay-predictor register-enrollment course-id initial-enthusiasm)

;; Update progress and check motivation decay
(contract-call? .certificate-motivation-decay-predictor update-progress course-id progress-percentage)

;; Get current motivation score
(contract-call? .certificate-motivation-decay-predictor get-motivation-score course-id student-address)
```

#### Skill Tree Fantasy vs Actual Competency Calculator

```clarity
;; Record course promises vs reality
(contract-call? .skill-tree-fantasy-vs-actual-competency-calculator record-course-promise course-id promised-skills)

;; Update actual competency achieved
(contract-call? .skill-tree-fantasy-vs-actual-competency-calculator update-competency course-id actual-skills)

;; Calculate competency gap
(contract-call? .skill-tree-fantasy-vs-actual-competency-calculator calculate-gap course-id)
```

## Development

### Running Tests

```bash
# Run all tests
clarinet test

# Run specific contract tests
clarinet test --filter certificate-motivation-decay-predictor
clarinet test --filter skill-tree-fantasy-vs-actual-competency-calculator
```

### Contract Development

1. Create new contracts:
```bash
clarinet contract new contract-name
```

2. Validate syntax:
```bash
clarinet check
```

3. Test locally:
```bash
clarinet console
```

## Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature-name`
3. Make your changes and test thoroughly
4. Commit your changes: `git commit -am 'Add new feature'`
5. Push to the branch: `git push origin feature-name`
6. Submit a pull request

## Humor and Philosophy

This project embraces the universal truth that our learning ambitions often exceed our follow-through. By gamifying the gap between purchase intention and actual progress, we hope to:

- Encourage more realistic goal setting
- Provide insights into learning behavior patterns
- Create accountability through blockchain transparency
- Turn procrastination data into actionable insights

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or feature requests, please open an issue on GitHub or contact the development team.

## Acknowledgments

- Stacks Foundation for the blockchain infrastructure
- Hiro Systems for Clarinet development tools
- The education technology community for inspiring this project
- All the course buyers who never made it past module 3 - this one's for you!

---

*"The road to wisdom is paved with unfinished online courses."* - Ancient Proverb (probably)