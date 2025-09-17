# BookClub - Decentralized Reading Community Platform


A blockchain-based platform for book reviews, reading challenges, and literary community engagement built on the Stacks blockchain. BookClub connects readers worldwide through shared literary experiences, verified reading progress, and community-driven book discovery.

## Overview

BookClub revolutionizes the reading experience by creating a decentralized platform where readers can:
- Track reading progress with verifiable completion status
- Discover books through community-curated registry with detailed metadata
- Write and share comprehensive book reviews with rating systems
- Participate in reading challenges with time-bound goals
- Build comprehensive reader profiles with genre preferences and achievements
- Earn BRT (BookClub Reader Token) rewards for community participation
- Achieve reading milestones and track personal literary journey

## Key Features

### Core Functionality
- **Book Registry**: Community-maintained database with title, author, genre, and ISBN tracking
- **Reading Progress**: Detailed page-by-page progress tracking with completion verification
- **Review System**: Comprehensive 10-point rating system with detailed text reviews
- **Reading Challenges**: Time-bound community challenges with participant tracking
- **Reader Profiles**: Genre preferences, reading statistics, and achievement tracking

### Literary Community Features
- **Genre Classification**: Fiction, mystery, sci-fi, romance, and non-fiction categorization
- **Progress Verification**: Page count validation ensures authentic reading completion
- **Challenge Creation**: Reader-level 3+ users can create community challenges
- **Review Authentication**: Only completed readers can write verified reviews
- **Milestone System**: Recognition for reading volume and community contributions

### Token Economics
- **Token**: BookClub Reader Token (BRT)
- **Total Supply**: 50,000 BRT
- **Decimals**: 6
- **Reward Structure**:
  - Book Completion: 5 BRT
  - Book Review: 3 BRT
  - Challenge Completion: 8 BRT
  - Milestone Achievement: 12 BRT

## Smart Contract Architecture

### Data Structures

#### Reader Profiles
```clarity
{
  username: (string-ascii 32),
  favorite-genre: (string-ascii 16),  // "fiction", "mystery", "sci-fi", "romance", "non-fiction"
  books-read: uint,
  reviews-written: uint,
  challenges-completed: uint,
  reader-level: uint,                 // 1-10 progression
  join-date: uint
}
```

#### Book Registry
```clarity
{
  title: (string-ascii 64),
  author: (string-ascii 32),
  genre: (string-ascii 16),
  pages: uint,
  isbn: (string-ascii 20),
  submitter: principal,
  verified: bool                      // Admin verification status
}
```

#### Reading Progress
```clarity
{
  pages-read: uint,
  start-date: uint,
  completion-date: uint,
  completed: bool                     // Verified completion status
}
```

#### Book Reviews
```clarity
{
  rating: uint,                       // 1-10 scale
  review-text: (string-ascii 256),
  review-date: uint,
  helpful-votes: uint
}
```

#### Reading Challenges
```clarity
{
  creator: principal,
  challenge-name: (string-ascii 64),
  target-books: uint,
  duration-days: uint,                // 7-365 days
  participants: uint,
  start-date: uint,
  active: bool
}
```

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Stacks CLI](https://docs.stacks.co/docs/command-line-interface) (optional)
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository:
```bash
git clone https://github.com/bookclub/reading-platform.git
cd bookclub-platform
```

2. Install dependencies:
```bash
clarinet install
```

3. Run tests:
```bash
clarinet test
```

4. Deploy locally:
```bash
clarinet console
```

## Usage Examples

### Adding a Book to Registry
```clarity
;; Add a new book with complete metadata
(contract-call? .bookclub add-book 
  "The Midnight Library" 
  "Matt Haig"
  "fiction"
  u288    ;; 288 pages
  "9780525559474")
```

### Starting and Tracking Reading Progress
```clarity
;; Begin reading a book
(contract-call? .bookclub start-reading u1)

;; Update progress as you read
(contract-call? .bookclub update-progress u1 u150)  ;; Read 150 pages

;; Complete the book (triggers automatic rewards)
(contract-call? .bookclub update-progress u1 u288)  ;; Finished all 288 pages
```

### Writing Book Reviews
```clarity
;; Write a comprehensive review (requires completed reading)
(contract-call? .bookclub write-review 
  u1 
  u8 
  "A thought-provoking exploration of life's possibilities. Haig masterfully weaves philosophy with storytelling, creating a deeply moving narrative about regret, choice, and the infinite nature of human potential.")
```

### Creating Reading Challenges
```clarity
;; Create a community challenge (requires reader-level 3+)
(contract-call? .bookclub create-challenge
  "Summer Reading Sprint"
  u5      ;; Read 5 books
  u90)    ;; 90-day duration
```

### Participating in Challenges
```clarity
;; Join an active challenge
(contract-call? .bookclub join-challenge u1)

;; Complete challenge after meeting requirements
(contract-call? .bookclub complete-challenge u1)
```

### Claiming Milestones
```clarity
;; Claim milestone for reading 10 books
(contract-call? .bookclub claim-milestone "reader-10")

;; Claim milestone for writing 25 reviews
(contract-call? .bookclub claim-milestone "reviewer-25")

;; Claim milestone for completing 5 challenges
(contract-call? .bookclub claim-milestone "challenger-5")
```

## Read-Only Functions

Query platform data without transaction costs:

```clarity
;; Get reader profile with statistics
(contract-call? .bookclub get-reader-profile 'ST1READER...)

;; Get book details from registry
(contract-call? .bookclub get-book u1)

;; Check reading progress for specific book
(contract-call? .bookclub get-reading-progress u1 'ST1READER...)

;; Get book review details
(contract-call? .bookclub get-review u1 'ST1REVIEWER...)

;; Get challenge information
(contract-call? .bookclub get-challenge u1)

;; Check BRT token balance
(contract-call? .bookclub get-balance 'ST1USER...)
```

## Token Reward System

### Earning BRT Tokens

#### Reading Activities
- **Book Completion**: 5 BRT for finishing any book (verified by page count)
- **Book Reviews**: 3 BRT for writing detailed reviews (requires completion)
- **Challenge Completion**: 8 BRT for meeting challenge goals within timeframe

#### Community Milestones
- **"reader-10"**: 12 BRT for reading 10 books
- **"reviewer-25"**: 12 BRT for writing 25 reviews
- **"challenger-5"**: 12 BRT for completing 5 challenges

### Progression System
- **Reader Levels**: 1-10 levels based on books completed
- **Level Advancement**: Each completed book increases reader level
- **Feature Unlocks**: Level 3+ readers can create community challenges
- **Community Recognition**: Higher levels indicate experienced readers

## Security Features

- **Reading Verification**: Page count validation ensures authentic completion
- **Review Authentication**: Only readers who completed books can write reviews
- **Challenge Integrity**: Creator cannot participate in their own challenges
- **Duplicate Prevention**: Users cannot review same book twice
- **Supply Management**: Token minting caps prevent inflation
- **Admin Controls**: Book verification system for quality assurance

## Community Features

### Book Discovery
- Genre-based browsing and filtering
- Community-submitted book registry
- Admin verification for quality control
- ISBN tracking for book identification
- Author and title search capabilities

### Social Reading
- Progress sharing and comparison
- Review-based book recommendations
- Challenge leaderboards and participation tracking
- Milestone celebrations and recognition
- Genre preference matching

### Quality Assurance
- Verified completion before reviews
- Page count validation for progress
- Admin book verification system
- Community-driven helpful vote system (extensible)
- Reader level requirements for challenge creation

## API Integration Examples

### Mobile App Integration
```javascript
// Track reading progress
const updateProgress = await stacksApi.makeContractCall({
  contractAddress: 'ST1...',
  contractName: 'bookclub',
  functionName: 'update-progress',
  functionArgs: [
    uintCV(bookId),
    uintCV(pagesRead)
  ]
});

// Get reader dashboard data
const profile = await stacksApi.callReadOnlyFunction({
  contractAddress: 'ST1...',
  contractName: 'bookclub',
  functionName: 'get-reader-profile',
  functionArgs: [principalCV(userAddress)]
});
```

### Web Platform Integration
```javascript
// Display book catalog
const book = await stacksApi.callReadOnlyFunction({
  contractAddress: 'ST1...',
  contractName: 'bookclub',
  functionName: 'get-book',
  functionArgs: [uintCV(bookId)]
});

// Show active challenges
const challenge = await stacksApi.callReadOnlyFunction({
  contractAddress: 'ST1...',
  contractName: 'bookclub',
  functionName: 'get-challenge',
  functionArgs: [uintCV(challengeId)]
});
```

## Roadmap

### Phase 1: Core Platform
- [x] Book registry and metadata management
- [x] Reading progress tracking with verification
- [x] Review system with ratings
- [x] Basic reader profiles and rewards

### Phase 2: Community Enhancement
- [ ] Advanced search and filtering
- [ ] Book recommendation algorithms
- [ ] Social following and friend systems
- [ ] Reading group formation tools

### Phase 3: Advanced Features
- [ ] Integration with book APIs (Goodreads, OpenLibrary)
- [ ] E-book reading integration
- [ ] Audio book progress tracking
- [ ] Author verification and engagement

### Phase 4: Ecosystem Expansion
- [ ] Publisher partnerships and promotions
- [ ] Book club meeting coordination
- [ ] Literary event integration
- [ ] Educational institution partnerships

## Contributing

We welcome contributions from the literary community!

### Development Workflow
1. Fork the repository
2. Create feature branch (`git checkout -b feature/book-clubs`)
3. Write tests for new functionality
4. Ensure all tests pass (`clarinet test`)
5. Commit changes (`git commit -m 'Add book club features'`)
6. Push to branch (`git push origin feature/book-clubs`)
7. Create Pull Request

### Community Guidelines
- Promote diverse reading experiences
- Respect different literary tastes and genres
- Encourage inclusive participation
- Maintain accurate book information
- Support new readers with helpful reviews

## Technical Specifications

### Performance Considerations
- Efficient data structures for book discovery
- Minimal gas costs for frequent progress updates
- Optimized token reward calculations
- Scalable challenge participation tracking

### Data Validation
- ISBN format validation (future enhancement)
- Page count reasonableness checks
- Genre standardization
- Review length and quality guidelines

## Known Limitations

- Progress tracking requires manual page updates (no automatic detection)
- Challenge duration is fixed upon creation (cannot be extended)
- Review system allows only one review per user per book
- Book verification is centralized (admin-only)

## Documentation

- [Smart Contract API](docs/api.md)
- [Reading Challenge Guide](docs/challenges.md)
- [Book Registry Standards](docs/books.md)
- [Mobile Integration](docs/mobile.md)

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Community & Support

- **Website**: [bookclub.community](https://bookclub.community)
- **Discord**: [Join our reading community](https://discord.gg/bookclub)
- **Twitter**: [@BookClubDAO](https://twitter.com/bookclubDAO)
- **Reddit**: [r/BookClubBlockchain](https://reddit.com/r/bookclubblockchain)
- **Email**: support@bookclub.community
- **Documentation**: [docs.bookclub.community](https://docs.bookclub.community)

---

**Connecting readers worldwide through blockchain-verified literary experiences**
