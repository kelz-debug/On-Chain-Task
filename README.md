# QuestChain - Gamified Task Completion on Stacks

## Introduction

QuestChain transforms real-world task completion into an RPG-style adventure on the blockchain. Stake STX to complete quests, earn glory points, climb leaderboards, and achieve legendary status through consistent participation.

## Core Concept

Traditional task management apps lack motivation. QuestChain adds game mechanics:
- **Skin in the Game**: Stake STX to complete tasks (refundable by game master)
- **Glory Points**: Earn tradeable tokens for each quest
- **Daily Streaks**: Maintain consecutive daily quest completion for status
- **Legend Trophies**: Unlock special rewards at 30x stake threshold
- **Public Accountability**: All quest completions are on-chain and verifiable

## How to Play

### Step 1: Choose Your Quest
Decide what task you want to complete. Examples:
- "morning-workout" - Exercise before 9am
- "code-contribution" - Commit to open source project
- "meditation-session" - 20 minutes mindfulness
- "language-practice" - Study foreign language
- "creative-work" - Write, draw, or compose for 1 hour

### Step 2: Stake Your Commitment
Send the minimum stake (0.8 STX default) when starting your quest. This creates accountability - real money on the line motivates completion.

### Step 3: Complete & Earn
Finish your quest and receive glory points equal to your stake. Your quest is permanently recorded on-chain.

### Step 4: Build Your Streak
Complete quests within 144 blocks (~1 day) of your previous quest to maintain your daily streak. Long streaks signal dedication and consistency.

### Step 5: Reach Legend Status
After staking 24 STX total (30x the minimum), claim your legend trophy - a 5% bonus of all your staked glory points.

## Token Economics

### Glory Points (Fungible Token)
- **Minting**: 1:1 with stake amount on quest completion
- **Supply**: Uncapped, grows with platform usage
- **Utility**: Governance voting, NFT purchases, DEX trading
- **Bonus**: 5% additional points at legend rank

### Staking Model
Stakes are held by the contract and can be:
- Withdrawn by game master to reward quests
- Used as treasury for platform development
- Returned to players for verified completions
- Burned in DAO governance votes

## Quest Types

Popular quest categories:
- **Fitness**: workouts, runs, yoga sessions
- **Learning**: coding, reading, courses
- **Creativity**: writing, art, music production
- **Health**: meditation, meal prep, sleep tracking
- **Productivity**: deep work sessions, inbox zero
- **Social**: networking, mentoring, community service

## Technical Architecture

### Smart Contract Structure

**Fungible Token**: `glory-points`
- Represents quest completion achievements
- Tradeable on DEXs
- Used for platform governance

**Maps**:
1. `player-records`: Aggregate player statistics
2. `quest-log`: Individual quest completion records

### Key Parameters
- **entry-stake**: Minimum STX per quest (default 0.8)
- **legend-rank-threshold**: 30x multiplier for trophy
- **trophy-bonus-rate**: 5% additional glory points
- **daily-quest-blocks**: 144 blocks (~24 hours)

### Functions Overview

**Player Functions**:
```clarity
;; Complete a quest with stake
(complete-quest stake-amount quest-type)

;; Claim legend trophy (30x requirement)
(claim-legend-trophy)
```

**Admin Functions**:
```clarity
;; Update minimum stake
(adjust-entry-stake new-amount)

;; Pause for maintenance
(toggle-pause)

;; Withdraw treasury
(collect-stakes amount)
```

**Read-Only**:
```clarity
;; Get player statistics
(get-player-stats player-address)

;; Get specific quest details
(get-quest-info quest-id)

;; Platform-wide metrics
(game-stats)
```

## Usage Examples

### Complete a Quest (CLI)
```bash
clarinet contracts call quest-chain complete-quest u800000 (some "morning-workout")
```

### Check Your Stats
```bash
clarinet contracts call quest-chain get-player-stats 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
```

### Claim Legend Trophy
```bash
clarinet contracts call quest-chain claim-legend-trophy
```

## Web3 Integration

```typescript
import { openContractCall } from '@stacks/connect';
import { uintCV, someCV, stringAsciiCV } from '@stacks/transactions';

async function completeQuest(stakeAmount: number, questType: string) {
  await openContractCall({
    contractAddress: 'SP...',
    contractName: 'quest-chain',
    functionName: 'complete-quest',
    functionArgs: [
      uintCV(stakeAmount),
      someCV(stringAsciiCV(questType))
    ],
    postConditions: [],
    onFinish: (data) => {
      console.log('Quest completed!', data);
      // Update UI with new glory points balance
    }
  });
}
```

## Error Handling

| Code | Error | Meaning |
|------|-------|---------|
| u500 | Forbidden | Admin-only function |
| u501 | Stake too low | Increase stake to minimum |
| u503 | Trophy taken | Already claimed legend status |
| u505 | Game paused | System under maintenance |
| u507 | Points too low | Need 30x stake for legend |
| u509 | Player missing | No quest history for address |
| u510 | Zero input | Amount must be greater than 0 |

## Leaderboard & Social Features

While not in the core contract, QuestChain supports:
- **Public Leaderboards**: Query all players and rank by total stakes or streaks
- **Guild Systems**: Group quests under shared principals for team challenges
- **Quest Verification**: Off-chain oracles can verify quest completion before stake return
- **Social Proof**: Share quest completion NFTs on Twitter/Discord

## Best Practices

### For Players
1. **Start Small**: Begin with 0.8 STX stakes to build the habit
2. **Be Consistent**: Daily quests build momentum and streaks
3. **Specific Quests**: Name quests clearly for better tracking
4. **Track Progress**: Check stats regularly to see improvement

### For Game Masters
1. **Fair Stakes**: Set minimums appropriate for your community
2. **Verify Completions**: Use off-chain verification before returning stakes
3. **Transparent Communication**: Announce parameter changes in advance
4. **Treasury Management**: Reinvest collected stakes into platform development

## Advanced Use Cases

### Corporate Wellness Programs
Companies stake on behalf of employees for health goals. Completed quests return stakes plus bonuses, creating positive reinforcement.

### Educational Institutions
Students stake commitment to study hours. Verified completion (via proctored sessions or assignment submission) unlocks stake returns plus course credits.

### Freelancer Productivity
Solo workers stake daily deep work sessions. Streak tracking and glory points create accountability without traditional management.

### Habit Formation Communities
Support groups collectively stake sobriety days, meditation hours, or creative practice. Shared accountability through blockchain transparency.

## Roadmap

### Phase 1 (Current - Q4 2025)
- ✅ Core quest staking and completion
- ✅ Glory points token system
- ✅ Daily streak tracking
- ✅ Legend trophy rewards

### Phase 2 (Q1 2026)
- Quest verification oracles
- NFT achievement badges with metadata
- Leaderboard smart contracts
- Guild/team quest mechanics

### Phase 3 (Q2 2026)
- Mobile app with push notifications
- Automated stake returns for verified quests
- Cross-platform glory point utility
- DAO governance launch

### Phase 4 (Q3 2026)
- AI quest suggestion engine
- Wearable device integration
- Quest marketplace (stake quests for others)
- Enterprise B2B solutions

## Testing

```bash
# Run test suite
clarinet test

# Deploy to devnet
clarinet integrate

# Deploy to testnet
clarinet deploy --testnet
```

Test coverage:
- Quest completion flows with various stakes
- Daily streak calculation edge cases
- Legend trophy eligibility verification
- Admin control access restrictions
- Pause/unpause functionality

## Security Considerations

- **Immutable Game Master**: Set at deployment, cannot change
- **Pausable**: Emergency stop for security incidents
- **Stake Protection**: Only game master can withdraw (implement multisig)
- **One-Time Trophies**: Legend rewards claimed once per address
- **Public Verification**: All quests visible on-chain

## Community

- **Discord**: discord.gg/questchain
- **Twitter**: @QuestChainSTX
- **Telegram**: t.me/questchain
- **GitHub**: github.com/questchain
- **Email**: quest@questchain.game

## Contributing

We need help with:
- Frontend development (React/Next.js)
- Quest verification oracles
- Mobile app development
- Documentation and tutorials
- Community management

**Process**:
1. Join Discord and introduce yourself
2. Pick an issue from GitHub
3. Fork and create feature branch
4. Submit PR with tests
5. Participate in code review

## FAQ

**Q: What happens to my stake?**
A: Stakes are held in the contract. The game master (typically a DAO or verified multisig) can return stakes to verified questers or use them for platform development.

**Q: Can I stake more than the minimum?**
A: Yes! Higher stakes show more commitment and earn more glory points.

**Q: How do I verify quest completion?**
A: Currently on honor system. Future versions will integrate oracles and verification mechanisms.

**Q: Are glory points worth anything?**
A: They're fungible tokens that can be traded on DEXs, used for governance, or exchanged for platform NFTs.

**Q: What if I miss a day?**
A: Your streak resets to 1, but all your previous stats remain. Just start a new streak!

**Q: Can I delete a quest?**
A: No, all quests are permanent on-chain records. Think carefully before staking!

## License

MIT License - Open source for gamified productivity

## Acknowledgments

Inspired by:
- Habitica's gamified task management
- Beeminder's commitment contracts
- StickK's behavioral economics
- The Stacks blockchain community

Built during the Stacks Gaming Hackathon 2025.

---

**Level up your life, one quest at a time.**