## Overview

This PR introduces two core Clarity smart contracts that enable developers to permanently track and analyze their technical interview experiences on the Stacks blockchain.

## Smart Contracts Implemented

### 1. LeetCode Guilt Accumulator (`leetcode-guilt-accumulator.clar`)

**Lines of Code:** 332

A comprehensive tracking system for algorithm practice sessions with guilt/shame quantification features.

**Key Features:**
- **Practice Session Recording**: Store detailed records including problem name, difficulty level (easy/medium/hard), time spent, and completion status
- **Shame Unit Calculation**: Automatic conversion of inactive days into quantified "shame units" using a multiplier-based algorithm
- **Streak Tracking**: Monitor current and longest practice streaks with automatic reset logic
- **Goal Management**: Set and track daily/weekly practice goals with validation
- **Difficulty Breakdown**: Separate counters for easy, medium, and hard problems solved
- **Statistics Dashboard**: Comprehensive user stats including total sessions, problems solved, and time invested

**Public Functions:**
- `record-practice-session`: Records a new practice session with validation
- `set-practice-goals`: Configures daily and weekly practice targets
- `calculate-current-shame`: Computes shame units based on inactivity period

**Read-Only Functions:**
- `get-user-stats`: Retrieves comprehensive user statistics
- `get-practice-session`: Fetches specific session details
- `get-shame-metrics`: Returns shame calculation data
- `get-user-goals`: Retrieves user's practice goals
- `get-total-sessions`: Global session count
- `get-total-problems-solved`: Global problems solved count
- `check-daily-goal-met`: Validates if user met their daily goal
- `get-current-streak`: Returns user's active streak

**Data Structures:**
- Practice sessions map with full session metadata
- User statistics with 9 tracked metrics
- Goal tracking with weekly progress
- Shame metrics with descriptive levels

### 2. Behavioral Question Cringe Archive (`behavioral-question-cringe-archive.clar`)

**Lines of Code:** 370

A sophisticated archival system for behavioral interview responses with cringe factor analytics.

**Key Features:**
- **Response Storage**: Archive behavioral questions, responses, categories, and interviewer feedback
- **Cringe Factor Calculation**: Dynamic cringe score based on quality rating and replay frequency
- **Category Organization**: Index responses by interview category (leadership, conflict, teamwork, etc.)
- **Tag System**: Flexible tagging (3am-replay-worthy, awkward, nailed-it) for easy retrieval
- **Quality Tracking**: 1-10 rating scale with average quality calculations
- **Replay Counter**: Track how many times you've revisited traumatic responses
- **Best/Worst Tracking**: Automatic identification of best and worst responses

**Public Functions:**
- `store-response`: Archive a new behavioral interview response with full metadata
- `replay-response`: Increment replay count and update cringe factor
- `update-response-quality`: Modify quality rating after reflection

**Read-Only Functions:**
- `get-response`: Retrieve response by ID
- `get-user-stats`: User's archival statistics
- `get-response-by-category`: Filter responses by category with index
- `get-response-by-tag`: Filter responses by tag with index
- `get-category-count`: Count responses in a category
- `get-tag-count`: Count tagged responses
- `get-total-responses`: Global response count
- `get-global-cringe-score`: Aggregate cringe across all users
- `get-cringe-level`: Convert cringe score to descriptive level
- `is-three-am-worthy`: Check if response exceeds cringe threshold

**Data Structures:**
- Response archive with 10 fields per response
- User statistics with 7 performance metrics
- Category and tag indexing for efficient lookups
- Cringe level thresholds (mild/moderate/severe/unbearable)

## Technical Implementation

**Clarity Version:** 2.x (using `stacks-block-height`)

**Design Principles:**
- No cross-contract dependencies (per requirements)
- All authorization checks use `tx-sender` validation
- Immutable records with on-chain timestamps
- Efficient map-based data structures
- Private helper functions for complex calculations

**Data Validation:**
- Difficulty level validation (1-3)
- Quality rating bounds checking (1-10)
- Goal validation (non-zero values)
- Comprehensive error codes for all failure cases

**Calculations:**
- Shame units: `base_shame_unit + (days_inactive * multiplier)`
- Cringe factor: `(11 - quality_rating) * (1 + replay_count)`
- Streak logic: Reset if >1 day gap, increment otherwise
- Average quality: Weighted calculation as new responses added

## Testing & Validation

✅ All contracts pass `clarinet check` with 0 errors
⚠️ 13 warnings for unchecked data (standard for user input)

**Test files generated:**
- `tests/leetcode-guilt-accumulator.test.ts`
- `tests/behavioral-question-cringe-archive.test.ts`

## Configuration Updates

**Clarinet.toml** updated with both contract definitions

## Code Quality

- Clean, readable Clarity syntax
- Comprehensive inline comments
- Descriptive function and variable names
- Proper spacing and indentation
- Error handling for all edge cases

## Use Cases

1. **Interview Preparation**: Track algorithm practice consistency and identify weak areas
2. **Behavioral Response Analysis**: Review past answers and improve for future interviews
3. **Motivation System**: Use shame units to maintain practice discipline
4. **Pattern Recognition**: Identify common question categories and response strategies
5. **Progress Visualization**: Monitor improvement over time with statistics

## Future Enhancement Opportunities

- NFT minting for practice milestones
- Integration with popular coding platforms
- Social features for community learning
- Analytics dashboard for progress visualization
- Recommendation engine for weak areas

## Breaking Changes

None - This is the initial implementation.

## Migration Required

None - Fresh deployment.

## Documentation

Comprehensive README.md already merged to main branch with:
- Complete feature descriptions
- Usage examples with code snippets
- Architecture overview
- Installation and deployment instructions
- Security considerations

## Co-Authorship

Co-Authored-By: Warp <agent@warp.dev>
