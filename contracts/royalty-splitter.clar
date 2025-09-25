;; Music Royalty Distribution Smart Contract
;; Automated distribution of music streaming royalties to artists, producers, and rights holders

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-percentage (err u101))
(define-constant err-stakeholder-not-found (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-stakeholder-already-exists (err u105))
(define-constant err-total-percentage-exceeded (err u106))
(define-constant err-no-stakeholders (err u107))
(define-constant err-distribution-failed (err u108))
(define-constant err-invalid-limit (err u109))
(define-constant max-percentage u10000) ;; 100.00% represented as 10000 (basis points)
(define-constant min-payout-amount u1000000) ;; Minimum payout in microSTX (0.001 STX)

;; Data structures
(define-map stakeholders principal {
    percentage: uint,
    total-received: uint,
    payment-count: uint,
    active: bool
})

(define-map payment-history uint {
    amount: uint,
    timestamp: uint,
    block-height: uint,
    stakeholder-count: uint,
    distribution-id: uint
})

(define-map distribution-details { distribution-id: uint, stakeholder: principal } {
    amount-received: uint,
    percentage-used: uint,
    timestamp: uint
})

;; Contract state variables
(define-data-var total-stakeholders uint u0)
(define-data-var total-percentage-allocated uint u0)
(define-data-var total-payments-processed uint u0)
(define-data-var total-amount-distributed uint u0)
(define-data-var next-distribution-id uint u1)
(define-data-var contract-balance uint u0)
(define-data-var minimum-payout uint min-payout-amount)

;; Authorization functions
(define-private (is-contract-owner)
    (is-eq tx-sender contract-owner))

(define-private (validate-percentage (percentage uint))
    (and (> percentage u0) (<= percentage max-percentage)))

(define-private (validate-amount (amount uint))
    (> amount u0))

;; Stakeholder management functions
(define-public (register-stakeholder (stakeholder principal) (percentage uint))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (asserts! (validate-percentage percentage) err-invalid-percentage)
        (asserts! (is-none (map-get? stakeholders stakeholder)) err-stakeholder-already-exists)
        
        (let (
            (current-total (var-get total-percentage-allocated))
            (new-total (+ current-total percentage))
        )
            (asserts! (<= new-total max-percentage) err-total-percentage-exceeded)
            
            (map-set stakeholders stakeholder {
                percentage: percentage,
                total-received: u0,
                payment-count: u0,
                active: true
            })
            
            (var-set total-stakeholders (+ (var-get total-stakeholders) u1))
            (var-set total-percentage-allocated new-total)
            
            (ok { stakeholder: stakeholder, percentage: percentage, total-allocated: new-total })
        )
    )
)

(define-public (update-stakeholder-percentage (stakeholder principal) (new-percentage uint))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (asserts! (validate-percentage new-percentage) err-invalid-percentage)
        
        (match (map-get? stakeholders stakeholder)
            stakeholder-data
            (let (
                (old-percentage (get percentage stakeholder-data))
                (current-total (var-get total-percentage-allocated))
                (adjusted-total (- current-total old-percentage))
                (new-total (+ adjusted-total new-percentage))
            )
                (asserts! (<= new-total max-percentage) err-total-percentage-exceeded)
                
                (map-set stakeholders stakeholder
                    (merge stakeholder-data { percentage: new-percentage })
                )
                
                (var-set total-percentage-allocated new-total)
                (ok { stakeholder: stakeholder, old-percentage: old-percentage, new-percentage: new-percentage })
            )
            err-stakeholder-not-found
        )
    )
)

(define-public (deactivate-stakeholder (stakeholder principal))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        
        (match (map-get? stakeholders stakeholder)
            stakeholder-data
            (begin
                (map-set stakeholders stakeholder
                    (merge stakeholder-data { active: false })
                )
                
                (let (
                    (percentage (get percentage stakeholder-data))
                    (current-total (var-get total-percentage-allocated))
                )
                    (var-set total-percentage-allocated (- current-total percentage))
                    (var-set total-stakeholders (- (var-get total-stakeholders) u1))
                    (ok { stakeholder: stakeholder, deactivated: true })
                )
            )
            err-stakeholder-not-found
        )
    )
)

;; Payment and distribution functions
(define-public (deposit-royalty)
    (let (
        (amount (stx-get-balance tx-sender))
    )
        (asserts! (validate-amount amount) err-invalid-amount)
        (asserts! (> (var-get total-stakeholders) u0) err-no-stakeholders)
        
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        
        (var-set contract-balance (+ (var-get contract-balance) amount))
        
        (let (
            (distribution-id (var-get next-distribution-id))
        )
            (map-set payment-history (var-get total-payments-processed) {
                amount: amount,
                timestamp: block-height,
                block-height: block-height,
                stakeholder-count: (var-get total-stakeholders),
                distribution-id: distribution-id
            })
            
            (var-set total-payments-processed (+ (var-get total-payments-processed) u1))
            (var-set next-distribution-id (+ distribution-id u1))
            
            (ok { deposited: amount, distribution-id: distribution-id })
        )
    )
)

(define-public (distribute-royalties)
    (begin
        (asserts! (> (var-get contract-balance) u0) err-insufficient-balance)
        (asserts! (> (var-get total-stakeholders) u0) err-no-stakeholders)
        
        (let (
            (total-amount (var-get contract-balance))
            (distribution-id (- (var-get next-distribution-id) u1))
        )
            (asserts! (> total-amount (var-get minimum-payout)) err-insufficient-balance)
            
            (var-set contract-balance u0)
            (var-set total-amount-distributed (+ (var-get total-amount-distributed) total-amount))
            
            (ok { 
                total-distributed: total-amount,
                distribution-id: distribution-id,
                stakeholder-count: (var-get total-stakeholders)
            })
        )
    )
)

(define-private (calculate-stakeholder-amount (total-amount uint) (percentage uint))
    (/ (* total-amount percentage) max-percentage)
)

(define-public (process-individual-payment (stakeholder principal) (total-amount uint))
    (match (map-get? stakeholders stakeholder)
        stakeholder-data
        (if (get active stakeholder-data)
            (let (
                (percentage (get percentage stakeholder-data))
                (amount-to-pay (calculate-stakeholder-amount total-amount percentage))
                (distribution-id (- (var-get next-distribution-id) u1))
            )
                (if (>= amount-to-pay (var-get minimum-payout))
                    (begin
                        (try! (as-contract (stx-transfer? amount-to-pay tx-sender stakeholder)))
                        
                        (map-set stakeholders stakeholder
                            (merge stakeholder-data {
                                total-received: (+ (get total-received stakeholder-data) amount-to-pay),
                                payment-count: (+ (get payment-count stakeholder-data) u1)
                            })
                        )
                        
                        (map-set distribution-details { distribution-id: distribution-id, stakeholder: stakeholder } {
                            amount-received: amount-to-pay,
                            percentage-used: percentage,
                            timestamp: block-height
                        })
                        
                        (ok { stakeholder: stakeholder, amount-paid: amount-to-pay })
                    )
                    (ok { stakeholder: stakeholder, amount-paid: u0 })
                )
            )
            (ok { stakeholder: stakeholder, amount-paid: u0 })
        )
        err-stakeholder-not-found
    )
)

;; Administrative functions
(define-public (set-minimum-payout (new-minimum uint))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (asserts! (validate-amount new-minimum) err-invalid-amount)
        
        (var-set minimum-payout new-minimum)
        (ok { new-minimum-payout: new-minimum })
    )
)

(define-public (emergency-withdrawal (amount uint))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (asserts! (validate-amount amount) err-invalid-amount)
        (asserts! (<= amount (var-get contract-balance)) err-insufficient-balance)
        
        (try! (as-contract (stx-transfer? amount tx-sender contract-owner)))
        (var-set contract-balance (- (var-get contract-balance) amount))
        
        (ok { withdrawn: amount, remaining-balance: (var-get contract-balance) })
    )
)

;; Read-only functions
(define-read-only (get-stakeholder-info (stakeholder principal))
    (map-get? stakeholders stakeholder)
)

(define-read-only (get-contract-stats)
    {
        total-stakeholders: (var-get total-stakeholders),
        total-percentage-allocated: (var-get total-percentage-allocated),
        total-payments-processed: (var-get total-payments-processed),
        total-amount-distributed: (var-get total-amount-distributed),
        contract-balance: (var-get contract-balance),
        minimum-payout: (var-get minimum-payout),
        next-distribution-id: (var-get next-distribution-id)
    }
)

(define-read-only (get-payment-history (payment-id uint))
    (map-get? payment-history payment-id)
)

(define-read-only (get-distribution-details (distribution-id uint) (stakeholder principal))
    (map-get? distribution-details { distribution-id: distribution-id, stakeholder: stakeholder })
)

(define-read-only (get-contract-owner)
    contract-owner
)

(define-read-only (calculate-potential-payout (stakeholder principal) (total-amount uint))
    (match (map-get? stakeholders stakeholder)
        stakeholder-data
        (if (get active stakeholder-data)
            (some (calculate-stakeholder-amount total-amount (get percentage stakeholder-data)))
            none
        )
        none
    )
)

(define-read-only (validate-total-allocation)
    {
        current-total: (var-get total-percentage-allocated),
        max-allowed: max-percentage,
        is-valid: (<= (var-get total-percentage-allocated) max-percentage),
        remaining-allocation: (- max-percentage (var-get total-percentage-allocated))
    }
)

;; Helper functions for batch operations
(define-read-only (get-stakeholder-percentage (stakeholder principal))
    (match (map-get? stakeholders stakeholder)
        stakeholder-data (some (get percentage stakeholder-data))
        none
    )
)

(define-read-only (is-stakeholder-active (stakeholder principal))
    (match (map-get? stakeholders stakeholder)
        stakeholder-data (get active stakeholder-data)
        false
    )
)


;; title: royalty-splitter
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

