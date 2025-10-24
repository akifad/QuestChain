;; QuestChain - Decentralized Quest & Reward Platform
;; Level up by completing real-world challenges

;; Constants
(define-constant guild-master tx-sender)
(define-constant err-quest-missing (err u601))
(define-constant err-no-permission (err u602))
(define-constant err-quest-done (err u603))
(define-constant err-gold-shortage (err u604))
(define-constant err-invalid-quest (err u605))
(define-constant err-quest-expired (err u606))

;; Data variables
(define-data-var quest-index uint u0)
(define-data-var guild-tax uint u180) ;; 1.8%

;; Quest board
(define-map active-quests
  uint
  {
    issuer: principal,
    objective: (string-ascii 100),
    bounty: uint,
    deadline: uint,
    completion: (string-ascii 11), ;; "available", "complete", "expired"
    champion: (optional principal)
  }
)

;; Adventurer profiles
(define-map adventurer-records
  principal
  {
    quests-cleared: uint,
    level: uint,
    gold-earned: uint
  }
)

;; Read-only functions
(define-read-only (get-quest (quest-id uint))
  (map-get? active-quests quest-id)
)

(define-read-only (get-adventurer (hero principal))
  (map-get? adventurer-records hero)
)

(define-read-only (quest-total)
  (var-get quest-index)
)

(define-read-only (tax-amount (bounty uint))
  (/ (* bounty (var-get guild-tax)) u10000)
)

;; Private functions
(define-private (level-up-hero (hero principal) (bounty uint))
  (let ((record (default-to {quests-cleared: u0, level: u1, gold-earned: u0} (map-get? adventurer-records hero))))
    (map-set adventurer-records hero {
      quests-cleared: (+ (get quests-cleared record) u1),
      level: (+ (get level record) u1),
      gold-earned: (+ (get gold-earned record) bounty)
    })
  )
)

;; Public functions

;; Create quest
(define-public (create-quest 
  (objective (string-ascii 100))
  (bounty-gold uint)
  (time-limit uint))
  (let ((quest-id (+ (var-get quest-index) u1))
        (deadline (+ block-height time-limit)))
    
    (asserts! (and (>= (len objective) u1) (<= (len objective) u100)) err-invalid-quest)
    (asserts! (> bounty-gold u0) err-invalid-quest)
    (asserts! (> time-limit u0) err-invalid-quest)
    (asserts! (>= (stx-get-balance tx-sender) bounty-gold) err-gold-shortage)
    
    (try! (stx-transfer? bounty-gold tx-sender (as-contract tx-sender)))
    
    (map-set active-quests quest-id {
      issuer: tx-sender,
      objective: objective,
      bounty: bounty-gold,
      deadline: deadline,
      completion: "available",
      champion: none
    })
    
    (var-set quest-index quest-id)
    (ok quest-id)
  )
)

;; Complete quest
(define-public (complete-quest (quest-id uint))
  (let ((quest (unwrap! (map-get? active-quests quest-id) err-quest-missing)))
    (asserts! (is-eq (get completion quest) "available") err-quest-done)
    (asserts! (<= block-height (get deadline quest)) err-quest-expired)
    (asserts! (not (is-eq tx-sender (get issuer quest))) err-no-permission)
    
    (let ((bounty (get bounty quest))
          (tax (tax-amount bounty))
          (reward (- bounty tax)))
      
      (map-set active-quests quest-id (merge quest {
        completion: "complete",
        champion: (some tx-sender)
      }))
      
      (try! (as-contract (stx-transfer? reward tx-sender tx-sender)))
      (level-up-hero tx-sender reward)
      
      (ok reward)
    )
  )
)

;; Abandon quest
(define-public (abandon-quest (quest-id uint))
  (let ((quest (unwrap! (map-get? active-quests quest-id) err-quest-missing)))
    (asserts! (is-eq tx-sender (get issuer quest)) err-no-permission)
    (asserts! (is-eq (get completion quest) "available") err-quest-done)
    
    (map-set active-quests quest-id (merge quest {completion: "expired"}))
    (try! (as-contract (stx-transfer? (get bounty quest) tx-sender (get issuer quest))))
    
    (ok quest-id)
  )
)

;; Extend quest time
(define-public (extend-quest (quest-id uint) (extra-blocks uint))
  (let ((quest (unwrap! (map-get? active-quests quest-id) err-quest-missing)))
    (asserts! (is-eq tx-sender (get issuer quest)) err-no-permission)
    (asserts! (is-eq (get completion quest) "available") err-quest-done)
    
    (map-set active-quests quest-id (merge quest {
      deadline: (+ (get deadline quest) extra-blocks)
    }))
    
    (ok (+ (get deadline quest) extra-blocks))
  )
)

;; Grant bonus gold
(define-public (grant-bonus (hero principal) (gold uint))
  (begin
    (asserts! (not (is-eq (as-contract tx-sender) hero)) err-invalid-quest)
    (asserts! (> gold u0) err-invalid-quest)
    (asserts! (>= (stx-get-balance tx-sender) gold) err-gold-shortage)
    (asserts! (not (is-eq tx-sender hero)) err-no-permission)
    
    (try! (stx-transfer? gold tx-sender hero))
    
    (let ((record (default-to {quests-cleared: u0, level: u1, gold-earned: u0} (map-get? adventurer-records hero))))
      (map-set adventurer-records hero (merge record {
        level: (+ (get level record) u1),
        gold-earned: (+ (get gold-earned record) gold)
      }))
    )
    
    (ok gold)
  )
)

;; Guild master function
(define-public (adjust-guild-tax (new-tax uint))
  (begin
    (asserts! (is-eq tx-sender guild-master) err-no-permission)
    (asserts! (<= new-tax u900) err-invalid-quest)
    (var-set guild-tax new-tax)
    (ok new-tax)
  )
)

(print "QuestChain activated - Adventure awaits!")