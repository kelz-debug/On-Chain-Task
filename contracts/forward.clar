;; QuestChain - Gamified On-Chain Task Completion System

(define-trait achievement-nft-trait
  (
    (transfer (uint principal principal) (response bool uint))
    (get-owner (uint) (response (optional principal) uint))
    (get-last-token-id () (response uint uint))
    (get-token-uri (uint) (response (optional (string-utf8 256)) uint))
  )
)

(define-constant ERR-FORBIDDEN (err u500))
(define-constant ERR-STAKE-LOW (err u501))
(define-constant ERR-BLOCKED (err u502))
(define-constant ERR-TROPHY-TAKEN (err u503))
(define-constant ERR-BAD-TARGET (err u504))
(define-constant ERR-PAUSED (err u505))
(define-constant ERR-TX-FAIL (err u506))
(define-constant ERR-POINTS-LOW (err u507))
(define-constant ERR-NFT-INVALID (err u508))
(define-constant ERR-PLAYER-MISSING (err u509))
(define-constant ERR-ZERO-INPUT (err u510))

(define-constant game-master tx-sender)
(define-constant trophy-metadata "https://questchain.game/trophy")
(define-constant legend-rank-threshold u30)
(define-constant trophy-bonus-rate u20)
(define-constant daily-quest-blocks u144)

(define-data-var entry-stake uint u800000)
(define-data-var total-stakes uint u0)
(define-data-var active-players uint u0)
(define-data-var game-paused bool false)
(define-data-var quest-sequence uint u0)

(define-map player-records 
    principal 
    {
        total-staked: uint,
        quests-done: uint,
        last-quest-block: uint,
        trophy-claimed: bool,
        daily-streak: uint
    }
)

(define-map quest-log 
    uint 
    {
        player: principal,
        stake-amount: uint,
        completion-block: uint,
        trophy-number: uint,
        quest-type: (optional (string-ascii 64))
    }
)

(define-fungible-token glory-points)

(define-private (check-master)
    (is-eq tx-sender game-master)
)

(define-private (load-player (adventurer principal))
    (default-to 
        {
            total-staked: u0,
            quests-done: u0,
            last-quest-block: u0,
            trophy-claimed: false,
            daily-streak: u0
        }
        (map-get? player-records adventurer)
    )
)

(define-private (record-quest (adventurer principal) (stake uint))
    (let (
        (stats (load-player adventurer))
        (completed (+ (get quests-done stats) u1))
        (staked-total (+ (get total-staked stats) stake))
        (streak-val (get daily-streak stats))
        (prev-block (get last-quest-block stats))
        (updated-streak (if (< (- block-height prev-block) daily-quest-blocks)
            (+ streak-val u1)
            u1))
    )
    (map-set player-records 
        adventurer
        {
            total-staked: staked-total,
            quests-done: completed,
            last-quest-block: block-height,
            trophy-claimed: (get trophy-claimed stats),
            daily-streak: updated-streak
        }
    ))
)

(define-public (complete-quest (stake uint) (quest-name (optional (string-ascii 64))))
    (begin
        (asserts! (not (var-get game-paused)) ERR-PAUSED)
        (asserts! (> stake u0) ERR-ZERO-INPUT)
        (asserts! (>= stake (var-get entry-stake)) ERR-STAKE-LOW)
        
        (try! (stx-transfer? stake tx-sender (as-contract tx-sender)))
        
        (var-set total-stakes (+ (var-get total-stakes) stake))
        (record-quest tx-sender stake)
        
        (try! (ft-mint? glory-points stake tx-sender))
        
        (map-set quest-log 
            (var-get quest-sequence)
            {
                player: tx-sender,
                stake-amount: stake,
                completion-block: block-height,
                trophy-number: (var-get quest-sequence),
                quest-type: quest-name
            }
        )
        
        (var-set quest-sequence (+ (var-get quest-sequence) u1))
        
        (if (is-eq (get quests-done (load-player tx-sender)) u1)
            (var-set active-players (+ (var-get active-players) u1))
            true
        )
        
        (ok true)
    )
)

(define-public (claim-legend-trophy)
    (let (
        (stats (load-player tx-sender))
    )
    (begin
        (asserts! (not (var-get game-paused)) ERR-PAUSED)
        (asserts! (>= (get total-staked stats) 
            (* (var-get entry-stake) legend-rank-threshold)) 
            ERR-POINTS-LOW)
        (asserts! (not (get trophy-claimed stats)) ERR-TROPHY-TAKEN)
        
        (map-set player-records 
            tx-sender
            (merge stats { trophy-claimed: true })
        )
        
        (try! (ft-mint? glory-points 
            (/ (get total-staked stats) trophy-bonus-rate) 
            tx-sender))
        
        (ok true)
    ))
)

(define-public (adjust-entry-stake (new-stake uint))
    (begin
        (asserts! (check-master) ERR-FORBIDDEN)
        (asserts! (> new-stake u0) ERR-ZERO-INPUT)
        (var-set entry-stake new-stake)
        (ok true)
    )
)

(define-public (toggle-pause)
    (begin
        (asserts! (check-master) ERR-FORBIDDEN)
        (var-set game-paused (not (var-get game-paused)))
        (ok true)
    )
)

(define-public (collect-stakes (amount uint))
    (begin
        (asserts! (check-master) ERR-FORBIDDEN)
        (asserts! (> amount u0) ERR-ZERO-INPUT)
        (try! (as-contract (stx-transfer? amount tx-sender game-master)))
        (ok true)
    )
)

(define-read-only (get-player-stats (adventurer principal))
    (match (map-get? player-records adventurer)
        data (ok data)
        ERR-PLAYER-MISSING
    )
)

(define-read-only (get-quest-info (id uint))
    (match (map-get? quest-log id)
        info (ok info)
        ERR-PLAYER-MISSING
    )
)

(define-read-only (game-stats)
    (ok {
        total-staked: (var-get total-stakes),
        player-count: (var-get active-players),
        min-stake: (var-get entry-stake),
        paused-state: (var-get game-paused),
        quest-counter: (var-get quest-sequence)
    })
)