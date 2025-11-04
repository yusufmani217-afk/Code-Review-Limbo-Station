# Code Review Limbo Station

**Where PRs wait, reflect, and achieve enlightenment instead of merging.**

## Overview

Code Review Limbo Station is a Clarity smart contract project that explores the metaphysical journey of pull requests through the review process. This project contains two interconnected smart contracts that capture the essence of modern code review workflows.

## Project Description

In the liminal space between code completion and deployment, pull requests enter a state of suspended animation—waiting for reviews, accumulating comments, and sometimes achieving a zen-like state of perpetual refinement. This project immortalizes that experience on the Stacks blockchain.

## Smart Contracts

### 1. approvals-schrodinger-cat
**Description:** PR both approved and not until you rebase.

This contract models the quantum superposition state of pull requests—simultaneously approved and requiring changes until the moment of observation (or rebase). It manages PR approval states, review requests, and the paradoxical nature of "approved with comments."

**Key Features:**
- Track PR approval states in quantum superposition
- Manage reviewer assignments and their approval status
- Handle rebase events that collapse the wave function
- Record the lifecycle of PRs through various states

### 2. suggestion-spiral-staircase
**Description:** Turns one nit into a twelve-comment odyssey.

This contract captures the recursive nature of code review suggestions, where a single comment spawns nested threads of discussion, counter-suggestions, and philosophical debates about naming conventions.

**Key Features:**
- Track suggestion threads and their nested replies
- Monitor comment escalation metrics
- Record the depth and complexity of review discussions
- Manage suggestion resolution states

## Technical Stack

- **Language:** Clarity (Smart Contract Language for Stacks)
- **Framework:** Clarinet
- **Blockchain:** Stacks
- **Testing:** Clarinet Test Framework

## Project Structure

```
Code-Review-Limbo-Station/
├── contracts/
│   ├── approvals-schrodinger-cat.clar
│   └── suggestion-spiral-staircase.clar
├── tests/
│   ├── approvals-schrodinger-cat_test.ts
│   └── suggestion-spiral-staircase_test.ts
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

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/yusufmani217-afk/Code-Review-Limbo-Station.git

# Navigate to project directory
cd Code-Review-Limbo-Station

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Open Clarinet console
clarinet console
```

## Testing

The project includes comprehensive test suites for both contracts. Run tests using:

```bash
clarinet test
```

## Contract Architecture

### Data Structures

Both contracts use efficient Clarity data types:
- Maps for storing PR and comment data
- Variables for tracking global state
- Tuples for complex data structures
- Lists for managing collections

### Security Considerations

- Principal-based authentication for all state-changing operations
- Input validation on all public functions
- Immutable records for audit trails
- No cross-contract calls (isolated contracts)

## Usage Examples

### Approvals Schrödinger Cat

```clarity
;; Submit a new PR for review
(contract-call? .approvals-schrodinger-cat submit-pr u1 "Fix critical bug")

;; Approve a PR
(contract-call? .approvals-schrodinger-cat approve-pr u1)

;; Trigger rebase (collapses quantum state)
(contract-call? .approvals-schrodinger-cat rebase-pr u1)
```

### Suggestion Spiral Staircase

```clarity
;; Create initial suggestion
(contract-call? .suggestion-spiral-staircase add-suggestion u1 "Consider renaming this variable")

;; Reply to suggestion (begin the spiral)
(contract-call? .suggestion-spiral-staircase reply-to-suggestion u1 "Which variable specifically?")

;; Track spiral depth
(contract-call? .suggestion-spiral-staircase get-thread-depth u1)
```

## Philosophy

This project is a commentary on the modern software development process, where:
- Approval is both certain and uncertain
- Simple suggestions spawn infinite complexity
- PRs exist in a state of perpetual review
- Code review becomes a form of meditation

## Contributing

While PRs are welcome, please note that they will enter the Limbo Station upon submission and may achieve enlightenment before merging.

## License

MIT License - Because even code in limbo deserves freedom.

## Acknowledgments

- To all PRs still waiting for review
- To every "nit" that sparked a philosophical debate
- To the reviewers who approve with 47 comments
- To the eternal cycle of rebase-push-repeat

## Contact

GitHub: [@yusufmani217-afk](https://github.com/yusufmani217-afk)

---

*"In the limbo between commit and merge, we find our true selves."*
