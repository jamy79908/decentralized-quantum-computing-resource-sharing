# Decentralized Quantum Computing Resource Sharing

A blockchain-based platform for sharing quantum computing resources in a decentralized manner, built on the Stacks blockchain using Clarity smart contracts.

## Overview

This project implements a decentralized quantum computing resource sharing system that allows users to:

- **Share quantum computing resources** with other users in the network
- **Earn and manage compute credits** through conservation and efficient usage
- **Schedule quantum computing tasks** in a fair and decentralized manner
- **Track resource utilization** and maintain system integrity

## Architecture

The system consists of two core smart contracts:

### 1. Compute Credits Contract
- **Purpose**: Conservation fund Smart Contract for managing compute credits
- **Features**:
  - Credit allocation and distribution
  - Usage tracking and conservation mechanisms
  - Reward system for resource providers
  - Anti-fraud and validation mechanisms

### 2. Task Scheduler Contract
- **Purpose**: Task scheduler Smart Contract for managing quantum computing jobs
- **Features**:
  - Task queue management
  - Priority scheduling algorithms
  - Resource allocation optimization
  - Execution status tracking

## Key Features

- **Decentralized Resource Sharing**: No central authority controls resource allocation
- **Conservation-Based Economics**: Incentivizes efficient resource usage through a credit system
- **Fair Scheduling**: Transparent and algorithmic task scheduling
- **Blockchain Security**: Leverages Stacks blockchain for immutable transaction records
- **Quantum Computing Focus**: Specialized for quantum computing workloads and requirements

## Smart Contract Architecture

### Compute Credits Contract
The compute credits contract manages the economic layer of the system:

- **Credit Management**: Handles creation, allocation, and destruction of compute credits
- **Conservation Fund**: Maintains a fund that rewards users for conserving resources
- **Usage Tracking**: Monitors how credits are spent and earned
- **Validation**: Ensures credits are used appropriately and prevents double-spending

### Task Scheduler Contract
The task scheduler contract manages the operational layer:

- **Queue Management**: Maintains queues of pending quantum computing tasks
- **Scheduling Logic**: Implements fair scheduling algorithms based on credits and priority
- **Resource Allocation**: Matches tasks with available quantum computing resources
- **Status Tracking**: Monitors task execution and completion status

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks development tool
- [Node.js](https://nodejs.org/) - For running tests
- [Git](https://git-scm.com/) - Version control

### Installation

1. Clone the repository:
```bash
git clone https://github.com/jamy79908/decentralized-quantum-computing-resource-sharing.git
cd decentralized-quantum-computing-resource-sharing
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

### Development

#### Running Tests
```bash
npm test
```

#### Local Development
```bash
clarinet console
```

#### Deploying to Testnet
```bash
clarinet deploy --testnet
```

## Usage Examples

### Allocating Compute Credits
```clarity
;; Allocate credits to a user
(contract-call? .compute-credits allocate-credits tx-sender u1000)
```

### Scheduling a Task
```clarity
;; Schedule a quantum computing task
(contract-call? .task-scheduler schedule-task 
  "quantum-simulation-job" 
  u100 ;; required credits
  u1)  ;; priority level
```

### Checking Task Status
```clarity
;; Get task status
(contract-call? .task-scheduler get-task-status u1)
```

## Contract Interfaces

### Compute Credits Public Functions
- `allocate-credits(recipient: principal, amount: uint)` - Allocate credits to a user
- `transfer-credits(recipient: principal, amount: uint)` - Transfer credits between users
- `spend-credits(amount: uint, purpose: (string-ascii 64))` - Spend credits for tasks
- `get-credit-balance(user: principal)` - Get user's credit balance

### Task Scheduler Public Functions
- `schedule-task(task-id: (string-ascii 64), credits: uint, priority: uint)` - Schedule a new task
- `update-task-status(task-id: uint, status: (string-ascii 32))` - Update task execution status
- `cancel-task(task-id: uint)` - Cancel a pending task
- `get-task-info(task-id: uint)` - Get detailed task information

## Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature-name`
3. Make your changes and test thoroughly
4. Commit your changes: `git commit -am 'Add some feature'`
5. Push to the branch: `git push origin feature-name`
6. Submit a pull request

## Testing Strategy

The project includes comprehensive tests for both contracts:

- **Unit Tests**: Test individual contract functions
- **Integration Tests**: Test contract interactions
- **Edge Case Tests**: Test boundary conditions and error scenarios
- **Performance Tests**: Ensure contracts scale appropriately

## Security Considerations

- **Input Validation**: All public functions validate input parameters
- **Access Control**: Appropriate permissions for sensitive operations
- **Reentrancy Protection**: Guards against reentrancy attacks
- **Integer Overflow**: Safe arithmetic operations throughout
- **Resource Limits**: Proper limits on resource allocation and usage

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For questions and support:
- Open an issue on GitHub
- Check the [documentation](https://docs.stacks.co/)
- Join the [Stacks community](https://stacks.org/community)

## Roadmap

- [ ] Advanced scheduling algorithms
- [ ] Multi-chain resource sharing
- [ ] Quantum circuit optimization
- [ ] Resource monitoring dashboard
- [ ] Mobile application interface
- [ ] API for third-party integrations

---

Built with ❤️ on the Stacks blockchain for the quantum computing community.
