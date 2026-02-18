# Tech Interview Trauma Replay System

A blockchain-based system for immortalizing and tracking technical interview experiences, built on the Stacks blockchain using Clarity smart contracts.

## Overview

The Tech Interview Trauma Replay System is a decentralized platform that allows developers to document, track, and analyze their technical interview experiences. This system provides two core smart contracts that work together to maintain a permanent record of interview sessions and behavioral question responses.

## Purpose

This project serves as:
- **Interview History Archive**: Store timestamped records of technical interviews
- **Performance Tracking**: Monitor algorithm practice habits and identify improvement areas
- **Behavioral Question Library**: Maintain a searchable archive of interview questions and responses
- **Accountability System**: Track days since last practice and encourage consistent preparation
- **Community Learning Tool**: Share anonymized interview experiences for mutual learning

## Smart Contracts

### 1. LeetCode Guilt Accumulator
Tracks algorithm practice sessions and converts inactive periods into quantifiable "shame units" to motivate consistent practice.

**Key Features:**
- Record practice sessions with difficulty levels
- Calculate time since last practice
- Generate guilt/shame metrics based on inactivity
- Track total problems solved and streaks
- Set and monitor practice goals

### 2. Behavioral Question Cringe Archive
Stores behavioral interview questions and responses for future reference and improvement.

**Key Features:**
- Archive behavioral questions with categories (leadership, conflict, teamwork, etc.)
- Store response quality ratings and interviewer feedback
- Tag responses for easy retrieval (3am-replay-worthy, awkward, nailed-it)
- Track response evolution over time
- Generate cringe scores for midnight self-reflection sessions

## Technical Architecture

### Built With
- **Blockchain**: Stacks (Bitcoin Layer)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet test suite

### Data Storage
All data is stored on-chain in Clarity maps and lists, ensuring:
- Permanent record keeping
- Transparent tracking
- Immutable history
- Decentralized access

## Use Cases

1. **Interview Preparation**: Review past questions and responses before new interviews
2. **Progress Tracking**: Monitor improvement in technical and behavioral skills
3. **Pattern Recognition**: Identify common question themes and weak areas
4. **Motivation Tool**: Use guilt/shame metrics to maintain practice consistency
5. **Learning Resource**: Study successful response patterns

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet (for mainnet deployment)
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/anucjzmxuat-del/Tech-Interview-Trauma-Replay-System.git

# Navigate to project directory
cd Tech-Interview-Trauma-Replay-System

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Development

```bash
# Create a new contract
clarinet contract new <contract-name>

# Start Clarinet console for interactive testing
clarinet console

# Deploy to devnet
clarinet integrate
```

## Contract Interactions

### LeetCode Guilt Accumulator

```clarity
;; Record a practice session
(contract-call? .leetcode-guilt-accumulator record-practice u3 "Binary Tree Traversal")

;; Check current shame units
(contract-call? .leetcode-guilt-accumulator get-shame-units tx-sender)

;; View practice stats
(contract-call? .leetcode-guilt-accumulator get-user-stats tx-sender)
```

### Behavioral Question Cringe Archive

```clarity
;; Archive a response
(contract-call? .behavioral-question-cringe-archive store-response 
  "Tell me about a time you failed" 
  "That one time I couldn't reverse a linked list..."
  u5)

;; Retrieve responses by tag
(contract-call? .behavioral-question-cringe-archive get-responses-by-tag "awkward")

;; Calculate cringe score
(contract-call? .behavioral-question-cringe-archive get-cringe-score tx-sender)
```

## Project Structure

```
Tech-Interview-Trauma-Replay-System/
├── contracts/
│   ├── leetcode-guilt-accumulator.clar
│   └── behavioral-question-cringe-archive.clar
├── tests/
│   ├── leetcode-guilt-accumulator.test.ts
│   └── behavioral-question-cringe-archive.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Testing

Run the complete test suite:

```bash
clarinet test
```

Run specific contract tests:

```bash
clarinet test tests/leetcode-guilt-accumulator.test.ts
clarinet test tests/behavioral-question-cringe-archive.test.ts
```

## Deployment

### Testnet Deployment

```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Security Considerations

- All functions include proper authorization checks using `tx-sender`
- Data validation ensures integrity of stored information
- No cross-contract dependencies to minimize attack surface
- Immutable records prevent data manipulation
- Public read functions for transparency

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for:
- Bug fixes
- Feature enhancements
- Documentation improvements
- Test coverage expansion

## Roadmap

- [ ] Add NFT minting for interview milestones
- [ ] Implement reputation system based on practice consistency
- [ ] Create interview preparation recommendations engine
- [ ] Add social features for community learning
- [ ] Develop analytics dashboard for progress visualization
- [ ] Integrate with popular coding platforms (LeetCode, HackerRank)

## License

MIT License - feel free to use this project for your own interview trauma therapy.

## Acknowledgments

Inspired by every developer who's experienced:
- The blank whiteboard moment
- The "I studied that yesterday" syndrome
- The 3am interview replay anxiety
- The "tell me about yourself" paralysis
- The post-interview code regret

Built with empathy for the interview grind. 💪

## Support

For questions, issues, or existential interview crisis support:
- Open an issue on GitHub
- Review the Clarity documentation: https://docs.stacks.co/clarity
- Join the Stacks Discord: https://discord.gg/stacks

---

*Remember: Every interview is a learning opportunity, even the traumatic ones. This system just makes sure you never forget them.* 😅
