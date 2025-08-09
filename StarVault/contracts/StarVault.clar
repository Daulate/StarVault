;; StarVault Smart Contract
;; Enhanced with input validation and safety checks

(define-constant VAULT-COMMANDER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u1))
(define-constant ERR-INVALID-EXPLORER (err u2))
(define-constant ERR-INSUFFICIENT-CREDITS (err u3))
(define-constant ERR-QUEST-NOT-FOUND (err u4))
(define-constant ERR-BADGE-EXISTS (err u5))
(define-constant ERR-BADGE-NOT-FOUND (err u6))
(define-constant ERR-INVALID-INPUT (err u7))

;; Helper functions for input validation
(define-private (is-valid-quest-id (id uint))
  (< id u1000000))

(define-private (is-valid-zone (zone uint))
  (and (> zone u0) (< zone u100)))

(define-private (is-valid-progress-rate (rate uint))
  (<= rate u100))

(define-private (is-valid-badge-title (title (string-ascii 100)))
  (and (> (len title) u0) (<= (len title) u100)))

(define-private (is-valid-achievement-log (log (string-ascii 255)))
  (and (> (len log) u0) (<= (len log) u255)))

;; Simplified username validation
(define-private (is-valid-username (username (string-ascii 50)))
  (and 
    (> (len username) u2)  ;; Minimum 3 characters
    (<= (len username) u50)  ;; Maximum 50 characters
  ))

;; Data Maps
(define-map explorer-profiles 
  principal 
  {
    username: (string-ascii 50),
    total-stars: uint,
    vault-level: uint,
    quests-completed: uint
  })

(define-map quest-tracking 
  { explorer: principal, quest-id: uint }
  {
    current-zone: uint,
    progress-rate: uint,
    completed: bool
  })

(define-map star-badges 
  { explorer: principal, badge-id: uint }
  {
    badge-title: (string-ascii 100),
    achievement-log: (string-ascii 255),
    star-reward: uint,
    earned-at: uint
  })

(define-map star-vault 
  principal 
  uint)

;; Helper function to check if badge exists
(define-private (badge-exists? (explorer principal) (badge-id uint))
  (is-some (map-get? star-badges { explorer: explorer, badge-id: badge-id })))

;; Public functions
(define-public (register-explorer (username (string-ascii 50)))
  (begin
    (asserts! (is-valid-username username) ERR-INVALID-INPUT)
    (asserts! (is-none (map-get? explorer-profiles tx-sender)) ERR-INVALID-EXPLORER)
    
    (map-set explorer-profiles 
      tx-sender 
      {
        username: username,
        total-stars: u0,
        vault-level: u1,
        quests-completed: u0
      })
    (ok true)))

(define-public (update-quest-status 
  (quest-id uint) 
  (current-zone uint) 
  (progress-rate uint))
  (let 
    ((explorer-profile (unwrap! 
      (map-get? explorer-profiles tx-sender) 
      ERR-INVALID-EXPLORER)))
    
    (asserts! (is-valid-quest-id quest-id) ERR-INVALID-INPUT)
    (asserts! (is-valid-zone current-zone) ERR-INVALID-INPUT)
    (asserts! (is-valid-progress-rate progress-rate) ERR-INVALID-INPUT)
    
    (map-set quest-tracking 
      { explorer: tx-sender, quest-id: quest-id }
      {
        current-zone: current-zone,
        progress-rate: progress-rate,
        completed: (is-eq progress-rate u100)
      })
    
    (map-set explorer-profiles 
      tx-sender 
      (merge explorer-profile { 
        quests-completed: (+ (get quests-completed explorer-profile) u1) 
      }))
    
    (ok true)))

(define-public (earn-star-badge 
  (badge-id uint) 
  (badge-title (string-ascii 100)) 
  (achievement-log (string-ascii 255)) 
  (star-reward uint))
  (let 
    ((explorer-profile (unwrap! 
      (map-get? explorer-profiles tx-sender) 
      ERR-INVALID-EXPLORER)))
    
    (asserts! (is-valid-badge-title badge-title) ERR-INVALID-INPUT)
    (asserts! (is-valid-achievement-log achievement-log) ERR-INVALID-INPUT)
    (asserts! (> star-reward u0) ERR-INVALID-INPUT)
    (asserts! 
      (not (badge-exists? tx-sender badge-id)) 
      ERR-BADGE-EXISTS)
    
    (map-set star-badges 
      { explorer: tx-sender, badge-id: badge-id }
      {
        badge-title: badge-title,
        achievement-log: achievement-log,
        star-reward: star-reward,
        earned-at: stacks-block-height
      })
    
    (map-set explorer-profiles 
      tx-sender 
      (merge explorer-profile { 
        total-stars: (+ (get total-stars explorer-profile) star-reward) 
      }))
    
    (ok true)))

(define-public (admin-reset-explorer-records (explorer principal))
  (begin
    (asserts! (is-eq tx-sender VAULT-COMMANDER) ERR-NOT-AUTHORIZED)
    (asserts! 
      (is-some (map-get? explorer-profiles explorer)) 
      ERR-INVALID-EXPLORER)
    
    (map-delete explorer-profiles explorer)
    (ok true)))

(define-public (mint-stars (amount uint))
  (begin
    (asserts! (> amount u0) ERR-INVALID-INPUT)
    
    (let 
      ((current-balance (default-to u0 (map-get? star-vault tx-sender))))
      (map-set star-vault 
        tx-sender 
        (+ current-balance amount))
      (ok true))))

;; Read-only functions
(define-read-only (get-explorer-profile (explorer principal))
  (map-get? explorer-profiles explorer))

(define-read-only (get-quest-progress (explorer principal) (quest-id uint))
  (map-get? quest-tracking { explorer: explorer, quest-id: quest-id }))

(define-read-only (get-explorer-badges (explorer principal))
  (begin
    (list 
      (map-get? star-badges { explorer: explorer, badge-id: u1 })
      (map-get? star-badges { explorer: explorer, badge-id: u2 })
      (map-get? star-badges { explorer: explorer, badge-id: u3 })
      (map-get? star-badges { explorer: explorer, badge-id: u4 })
      (map-get? star-badges { explorer: explorer, badge-id: u5 }))))

(define-read-only (get-star-balance (explorer principal))
  (default-to u0 (map-get? star-vault explorer)))