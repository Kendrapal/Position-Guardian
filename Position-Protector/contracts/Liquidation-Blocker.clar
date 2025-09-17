;; DeFi Position Guardian - Liquidation Protection Protocol Smart Contract
;; 
;; A comprehensive decentralized finance risk management system that provides automated
;; liquidation protection through intelligent position monitoring, dynamic collateral
;; management, and community-backed emergency interventions. The protocol offers users
;; customizable risk profiles, predictive liquidation alerts, and autonomous position
;; stabilization to prevent forced liquidations in volatile market conditions.
;;
;; Key Features:
;; - Continuous position health monitoring with predictive risk analytics
;; - Automated collateral reinforcement and emergency intervention system
;; - User-configurable protection parameters and risk tolerance settings
;; - Decentralized emergency response fund with transparent governance
;; - Comprehensive liquidation prevention metrics and historical analytics
;; - Community-driven governance with equitable fee distribution mechanisms

;; Contract owner and governance address
(define-constant contract-deployer-address tx-sender)

;; Error code definitions for comprehensive error handling
(define-constant ERR-UNAUTHORIZED-ACCESS (err u1001))
(define-constant ERR-INSUFFICIENT-BALANCE (err u1002))
(define-constant ERR-POSITION-NOT-FOUND (err u1003))
(define-constant ERR-INVALID-AMOUNT (err u1004))
(define-constant ERR-UNSAFE-COLLATERAL-RATIO (err u1005))
(define-constant ERR-PROTECTION-ALREADY-ENABLED (err u1006))
(define-constant ERR-PROTECTION-NOT-ACTIVE (err u1007))
(define-constant ERR-RISK-THRESHOLD-INVALID (err u1008))
(define-constant ERR-EMERGENCY-FUND-INSUFFICIENT (err u1009))
(define-constant ERR-PROTOCOL-PAUSED (err u1010))
(define-constant ERR-INVALID-PRINCIPAL-ADDRESS (err u1011))
(define-constant ERR-INVALID-EMERGENCY-CONTACT (err u1012))

;; Risk management and protection configuration constants
(define-constant minimum-safe-collateral-ratio u1500)
(define-constant critical-liquidation-threshold u1200)
(define-constant protection-service-fee-rate u100)
(define-constant percentage-basis-points u10000)
(define-constant maximum-emergency-assistance-amount u1000000000000)

;; Protocol state variables for global tracking
(define-data-var protocol-active-status bool true)
(define-data-var aggregate-protected-positions-value uint u0)
(define-data-var emergency-response-fund-balance uint u0)
(define-data-var liquidation-event-sequence-number uint u1)

;; User position data structure for comprehensive tracking
(define-map user-position-registry
  principal
  {
    total-collateral-deposited: uint,
    current-debt-obligation: uint,
    protection-service-active: bool,
    last-position-modification-block: uint,
    total-protection-fees-contributed: uint
  }
)

;; User protection preferences and configuration settings
(define-map protection-preference-settings
  principal
  {
    auto-collateral-topup-enabled: bool,
    trusted-emergency-responder: (optional principal),
    maximum-emergency-intervention-limit: uint,
    personalized-risk-warning-threshold: uint
  }
)

;; Historical liquidation event tracking for analytics
(define-map liquidation-event-archive
  uint
  {
    affected-user-address: principal,
    liquidated-debt-amount: uint,
    confiscated-collateral-amount: uint,
    liquidation-occurrence-block: uint,
    protection-was-active: bool
  }
)

;; Function to retrieve user position information
(define-read-only (get-user-position-details (user-wallet-address principal))
  (default-to
    {
      total-collateral-deposited: u0,
      current-debt-obligation: u0,
      protection-service-active: false,
      last-position-modification-block: u0,
      total-protection-fees-contributed: u0
    }
    (map-get? user-position-registry user-wallet-address)
  )
)

;; Calculate current collateralization ratio for risk assessment
(define-read-only (calculate-position-health-ratio (user-wallet-address principal))
  (let (
    (user-position-info (get-user-position-details user-wallet-address))
    (user-collateral-amount (get total-collateral-deposited user-position-info))
    (user-debt-amount (get current-debt-obligation user-position-info))
  )
    (if (is-eq user-debt-amount u0)
      (ok u0)
      (ok (/ (* user-collateral-amount percentage-basis-points) user-debt-amount))
    )
  )
)

;; Assess liquidation risk level for a user position
(define-read-only (evaluate-liquidation-danger-level (user-wallet-address principal))
  (let (
    (health-ratio-result (calculate-position-health-ratio user-wallet-address))
  )
    (if (is-ok health-ratio-result)
      (let (
        (current-health-ratio (unwrap-panic health-ratio-result))
      )
        (ok (< current-health-ratio critical-liquidation-threshold))
      )
      (err ERR-POSITION-NOT-FOUND)
    )
  )
)

;; Retrieve user protection configuration preferences
(define-read-only (get-user-protection-settings (user-wallet-address principal))
  (default-to
    {
      auto-collateral-topup-enabled: false,
      trusted-emergency-responder: none,
      maximum-emergency-intervention-limit: u0,
      personalized-risk-warning-threshold: u1300
    }
    (map-get? protection-preference-settings user-wallet-address)
  )
)

;; Calculate protection service fee based on collateral amount
(define-read-only (compute-protection-service-cost (collateral-deposit-amount uint))
  (/ (* collateral-deposit-amount protection-service-fee-rate) percentage-basis-points)
)

;; Get comprehensive protocol statistics and metrics
(define-read-only (get-protocol-status-overview)
  {
    aggregate-protected-positions-value: (var-get aggregate-protected-positions-value),
    emergency-response-fund-balance: (var-get emergency-response-fund-balance),
    protocol-active-status: (var-get protocol-active-status),
    minimum-safe-collateral-ratio: minimum-safe-collateral-ratio,
    critical-liquidation-threshold: critical-liquidation-threshold,
    total-liquidation-events-recorded: (- (var-get liquidation-event-sequence-number) u1)
  }
)

;; Retrieve specific liquidation event details
(define-read-only (get-liquidation-event-details (event-sequence-id uint))
  (map-get? liquidation-event-archive event-sequence-id)
)

;; Validate that provided address is not the transaction sender
(define-private (validate-external-user-address (target-address principal))
  (not (is-eq target-address tx-sender))
)

;; Validate optional principal addresses for emergency contacts
(define-private (validate-optional-emergency-contact (optional-contact-address (optional principal)))
  (match optional-contact-address
    contact-address (validate-external-user-address contact-address)
    true
  )
)

;; Verify protocol is currently operational and not paused
(define-private (ensure-protocol-operational)
  (ok (asserts! (var-get protocol-active-status) ERR-PROTOCOL-PAUSED))
)

;; Primary function for users to deposit collateral into their position
(define-public (deposit-additional-collateral (new-collateral-amount uint))
  (let (
    (existing-position-data (get-user-position-details tx-sender))
    (updated-total-collateral (+ (get total-collateral-deposited existing-position-data) new-collateral-amount))
  )
    (asserts! (> new-collateral-amount u0) ERR-INVALID-AMOUNT)
    (try! (ensure-protocol-operational))
    
    ;; Transfer STX from user to contract for collateral deposit
    (try! (stx-transfer? new-collateral-amount tx-sender (as-contract tx-sender)))
    
    ;; Update user position record with increased collateral
    (map-set user-position-registry tx-sender
      (merge existing-position-data {
        total-collateral-deposited: updated-total-collateral,
        last-position-modification-block: block-height
      })
    )
    
    ;; Update global protocol statistics
    (var-set aggregate-protected-positions-value 
      (+ (var-get aggregate-protected-positions-value) new-collateral-amount))
    
    (ok updated-total-collateral)
  )
)

;; Function for users to withdraw collateral while maintaining safety requirements
(define-public (withdraw-collateral-safely (requested-withdrawal-amount uint))
  (let (
    (existing-position-data (get-user-position-details tx-sender))
    (current-collateral-balance (get total-collateral-deposited existing-position-data))
    (current-debt-balance (get current-debt-obligation existing-position-data))
    (collateral-after-withdrawal (- current-collateral-balance requested-withdrawal-amount))
  )
    (asserts! (> requested-withdrawal-amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= current-collateral-balance requested-withdrawal-amount) ERR-INSUFFICIENT-BALANCE)
    (try! (ensure-protocol-operational))
    
    ;; Verify withdrawal maintains safe collateralization if debt exists
    (if (> current-debt-balance u0)
      (asserts! (>= (/ (* collateral-after-withdrawal percentage-basis-points) current-debt-balance) 
                    minimum-safe-collateral-ratio) ERR-UNSAFE-COLLATERAL-RATIO)
      true
    )
    
    ;; Execute withdrawal transfer back to user
    (try! (as-contract (stx-transfer? requested-withdrawal-amount tx-sender tx-sender)))
    
    ;; Update position data with reduced collateral amount
    (map-set user-position-registry tx-sender
      (merge existing-position-data {
        total-collateral-deposited: collateral-after-withdrawal,
        last-position-modification-block: block-height
      })
    )
    
    ;; Update global protected value tracking
    (var-set aggregate-protected-positions-value 
      (- (var-get aggregate-protected-positions-value) requested-withdrawal-amount))
    
    (ok collateral-after-withdrawal)
  )
)

;; Administrative function to synchronize debt balances from external protocols
(define-public (synchronize-external-debt-data (target-user-address principal) (updated-debt-amount uint))
  (let (
    (target-position-data (get-user-position-details target-user-address))
  )
    (asserts! (is-eq tx-sender contract-deployer-address) ERR-UNAUTHORIZED-ACCESS)
    (try! (ensure-protocol-operational))
    (asserts! (validate-external-user-address target-user-address) ERR-INVALID-PRINCIPAL-ADDRESS)
    
    ;; Update debt information from external lending protocol
    (map-set user-position-registry target-user-address
      (merge target-position-data {
        current-debt-obligation: updated-debt-amount,
        last-position-modification-block: block-height
      })
    )
    
    (ok updated-debt-amount)
  )
)

;; Enable liquidation protection service for user position
(define-public (activate-liquidation-protection)
  (let (
    (existing-position-data (get-user-position-details tx-sender))
    (user-collateral-value (get total-collateral-deposited existing-position-data))
    (required-service-fee (compute-protection-service-cost user-collateral-value))
  )
    (asserts! (not (get protection-service-active existing-position-data)) ERR-PROTECTION-ALREADY-ENABLED)
    (asserts! (> user-collateral-value u0) ERR-INSUFFICIENT-BALANCE)
    (try! (ensure-protocol-operational))
    
    ;; Collect protection service activation fee
    (try! (stx-transfer? required-service-fee tx-sender (as-contract tx-sender)))
    
    ;; Activate protection and record fee payment
    (map-set user-position-registry tx-sender
      (merge existing-position-data {
        protection-service-active: true,
        total-protection-fees-contributed: (+ (get total-protection-fees-contributed existing-position-data) required-service-fee),
        last-position-modification-block: block-height
      })
    )
    
    ;; Add fee to community emergency response fund
    (var-set emergency-response-fund-balance 
      (+ (var-get emergency-response-fund-balance) required-service-fee))
    
    (ok true)
  )
)

;; Disable liquidation protection service for user position
(define-public (deactivate-liquidation-protection)
  (let (
    (existing-position-data (get-user-position-details tx-sender))
  )
    (asserts! (get protection-service-active existing-position-data) ERR-PROTECTION-NOT-ACTIVE)
    (try! (ensure-protocol-operational))
    
    ;; Deactivate protection service
    (map-set user-position-registry tx-sender
      (merge existing-position-data {
        protection-service-active: false,
        last-position-modification-block: block-height
      })
    )
    
    (ok false)
  )
)

;; Configure personalized protection parameters and preferences
(define-public (configure-protection-preferences
  (enable-automatic-topup bool)
  (emergency-contact-wallet (optional principal))
  (maximum-emergency-assistance uint)
  (custom-risk-alert-level uint)
)
  (begin
    (asserts! (and (>= custom-risk-alert-level critical-liquidation-threshold)
                   (<= custom-risk-alert-level minimum-safe-collateral-ratio)) ERR-RISK-THRESHOLD-INVALID)
    (try! (ensure-protocol-operational))
    (asserts! (validate-optional-emergency-contact emergency-contact-wallet) ERR-INVALID-EMERGENCY-CONTACT)
    (asserts! (<= maximum-emergency-assistance maximum-emergency-assistance-amount) ERR-INVALID-AMOUNT)
    
    (map-set protection-preference-settings tx-sender {
      auto-collateral-topup-enabled: enable-automatic-topup,
      trusted-emergency-responder: emergency-contact-wallet,
      maximum-emergency-intervention-limit: maximum-emergency-assistance,
      personalized-risk-warning-threshold: custom-risk-alert-level
    })
    
    (ok true)
  )
)

;; Emergency intervention to rescue at-risk positions using community funds
(define-public (execute-position-rescue-operation (endangered-user-address principal) (rescue-collateral-amount uint))
  (let (
    (endangered-position-data (get-user-position-details endangered-user-address))
    (user-protection-settings (get-user-protection-settings endangered-user-address))
    (current-position-health (unwrap! (calculate-position-health-ratio endangered-user-address) ERR-POSITION-NOT-FOUND))
  )
    (asserts! (get protection-service-active endangered-position-data) ERR-PROTECTION-NOT-ACTIVE)
    (asserts! (< current-position-health (get personalized-risk-warning-threshold user-protection-settings)) ERR-RISK-THRESHOLD-INVALID)
    (asserts! (<= rescue-collateral-amount (get maximum-emergency-intervention-limit user-protection-settings)) ERR-INVALID-AMOUNT)
    (asserts! (>= (var-get emergency-response-fund-balance) rescue-collateral-amount) ERR-EMERGENCY-FUND-INSUFFICIENT)
    (try! (ensure-protocol-operational))
    
    ;; Utilize community emergency funds for position rescue
    (var-set emergency-response-fund-balance 
      (- (var-get emergency-response-fund-balance) rescue-collateral-amount))
    
    ;; Strengthen endangered position with emergency collateral injection
    (map-set user-position-registry endangered-user-address
      (merge endangered-position-data {
        total-collateral-deposited: (+ (get total-collateral-deposited endangered-position-data) rescue-collateral-amount),
        last-position-modification-block: block-height
      })
    )
    
    (ok rescue-collateral-amount)
  )
)

;; Record liquidation events for comprehensive tracking and analysis
(define-public (document-liquidation-occurrence
  (liquidated-user-address principal)
  (liquidated-debt-value uint)
  (confiscated-collateral-value uint)
)
  (let (
    (current-event-id (var-get liquidation-event-sequence-number))
    (liquidated-user-position (get-user-position-details liquidated-user-address))
    (protection-was-enabled (get protection-service-active liquidated-user-position))
  )
    (asserts! (is-eq tx-sender contract-deployer-address) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-external-user-address liquidated-user-address) ERR-INVALID-PRINCIPAL-ADDRESS)
    (asserts! (<= liquidated-debt-value maximum-emergency-assistance-amount) ERR-INVALID-AMOUNT)
    (asserts! (<= confiscated-collateral-value maximum-emergency-assistance-amount) ERR-INVALID-AMOUNT)
    
    ;; Store comprehensive liquidation event record
    (map-set liquidation-event-archive current-event-id {
      affected-user-address: liquidated-user-address,
      liquidated-debt-amount: liquidated-debt-value,
      confiscated-collateral-amount: confiscated-collateral-value,
      liquidation-occurrence-block: block-height,
      protection-was-active: protection-was-enabled
    })
    
    ;; Increment event tracking sequence
    (var-set liquidation-event-sequence-number (+ current-event-id u1))
    
    ;; Update or remove liquidated user position based on remaining collateral
    (if (>= confiscated-collateral-value (get total-collateral-deposited liquidated-user-position))
      (map-delete user-position-registry liquidated-user-address)
      (map-set user-position-registry liquidated-user-address
        (merge liquidated-user-position {
          total-collateral-deposited: (- (get total-collateral-deposited liquidated-user-position) confiscated-collateral-value),
          current-debt-obligation: (if (>= liquidated-debt-value (get current-debt-obligation liquidated-user-position))
                                       u0
                                       (- (get current-debt-obligation liquidated-user-position) liquidated-debt-value)),
          protection-service-active: false,
          last-position-modification-block: block-height
        })
      )
    )
    
    (ok current-event-id)
  )
)

;; Administrative function to toggle protocol operational status
(define-public (toggle-protocol-operational-state)
  (begin
    (asserts! (is-eq tx-sender contract-deployer-address) ERR-UNAUTHORIZED-ACCESS)
    (var-set protocol-active-status (not (var-get protocol-active-status)))
    (ok (var-get protocol-active-status))
  )
)

;; Administrative function to withdraw funds from emergency response fund
(define-public (withdraw-emergency-fund-reserves (withdrawal-amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-deployer-address) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (>= (var-get emergency-response-fund-balance) withdrawal-amount) ERR-INSUFFICIENT-BALANCE)
    
    (try! (as-contract (stx-transfer? withdrawal-amount tx-sender contract-deployer-address)))
    (var-set emergency-response-fund-balance 
      (- (var-get emergency-response-fund-balance) withdrawal-amount))
    
    (ok withdrawal-amount)
  )
)