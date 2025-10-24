# QuestChain - Gamified Task Completion System

RPG-style quest platform where users level up by completing real-world challenges for gold bounties.

## Overview

QuestChain gamifies task completion with adventure mechanics. Create quests, complete challenges, earn gold, and level up your adventurer profile.

## Key Features

- **Quest Board**: Issue challenges with gold bounties
- **Hero Progression**: Level up through quest completion
- **RPG Mechanics**: Adventure-themed terminology and rewards
- **Quest Management**: Abandon or extend active quests
- **Bonus Gold**: Extra rewards for exceptional completion
- **Guild Tax**: 1.8% platform fee

## Core Functions

### For Quest Issuers
- `create-quest(objective, bounty, time-limit)` - Issue new challenge
- `abandon-quest(quest-id)` - Cancel and refund bounty
- `extend-quest(quest-id, extra-blocks)` - Add more time
- `grant-bonus(hero, gold)` - Reward bonus gold

### For Adventurers
- `complete-quest(quest-id)` - Finish quest and claim bounty
- `get-adventurer(address)` - View hero stats

### Read-Only
- `get-quest(quest-id)` - Quest details
- `quest-total()` - Total quests created
- `tax-amount(bounty)` - Calculate guild tax

## Game Loop

1. **Issuer** creates quest with gold bounty (escrowed)
2. **Hero** completes quest before deadline
3. **Gold** awarded minus guild tax
4. **Level up** with increased stats and prestige

## Quest Status

- `available` - Open for heroes
- `complete` - Finished by champion
- `expired` - Abandoned or timed out

## Error Codes

- `u601` - Quest not found
- `u602` - No permission
- `u603` - Quest already done
- `u604` - Gold shortage
- `u605` - Invalid quest
- `u606` - Quest expired

## Guild Master

Platform admin adjusts guild tax (max 9%):
```clarity
(adjust-guild-tax new-rate)
```

## Perfect For

- Gamified learning apps
- Fitness challenges
- Habit tracking
- Community tasks
- Educational platforms

---

**Adventure Awaits | Powered by Stacks**