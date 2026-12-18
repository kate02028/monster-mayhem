# Monster Mayhem — Game & Turn State Machine

## 1. Game Lifecycle States

```mermaid
stateDiagram-v2
    [*] --> WAITING : Game created
    WAITING --> IN_PROGRESS : Players == capacity
    IN_PROGRESS --> FINISHED : One player remains (Winner)
    IN_PROGRESS --> FINISHED : Zero players remain (Draw)
    IN_PROGRESS --> FINISHED : Moderator ends game early
    WAITING --> FINISHED : Moderator ends game early
    FINISHED --> [*]