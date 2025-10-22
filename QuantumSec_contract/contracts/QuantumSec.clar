;; title: QuantumSec
;; version: 1.0.0
;; summary: Post-quantum security token tracking quantum-resistant algorithms
;; description: A smart contract for managing quantum-resistant cryptographic algorithms,
;;              tracking cryptographic transitions, and monitoring cyber defense metrics

;; traits
;;

;; token definitions
;; Define the security token for quantum-resistant tracking
(define-fungible-token quantum-sec-token)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-algorithm (err u104))
(define-constant err-invalid-status (err u105))
(define-constant err-insufficient-balance (err u106))

;; Algorithm security levels
(define-constant security-level-low u1)
(define-constant security-level-medium u2)
(define-constant security-level-high u3)
(define-constant security-level-quantum-resistant u4)

;; Transition status
(define-constant status-pending u1)
(define-constant status-in-progress u2)
(define-constant status-completed u3)
(define-constant status-failed u4)

;; data vars
;;
(define-data-var total-algorithms-registered uint u0)
(define-data-var total-transitions uint u0)
(define-data-var total-threats-detected uint u0)
(define-data-var contract-paused bool false)

;; data maps
;;

;; Map to store quantum-resistant algorithms
(define-map quantum-algorithms
  { algorithm-id: uint }
  {
    name: (string-ascii 64),
    algorithm-type: (string-ascii 32),
    security-level: uint,
    registered-by: principal,
    registered-at: uint,
    is-active: bool,
    threat-resistance-score: uint
  }
)

;; Map to track cryptographic transitions
(define-map crypto-transitions
  { transition-id: uint }
  {
    from-algorithm: uint,
    to-algorithm: uint,
    initiated-by: principal,
    initiated-at: uint,
    completed-at: (optional uint),
    status: uint,
    success-rate: uint
  }
)

;; Map to track cyber defense metrics
(define-map defense-metrics
  { entity: principal, metric-id: uint }
  {
    threat-type: (string-ascii 32),
    severity: uint,
    detected-at: uint,
    mitigated: bool,
    algorithm-used: uint
  }
)

;; Map to track user token balances and permissions
(define-map authorized-operators
  { operator: principal }
  { authorized: bool }
)

;; Map to track algorithm certifications
(define-map algorithm-certifications
  { algorithm-id: uint, certification-type: (string-ascii 32) }
  {
    certified: bool,
    certified-at: uint,
    expiry: uint
  }
)

;; public functions
;;

;; Initialize and mint tokens to contract owner
(define-public (initialize (initial-supply uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (try! (ft-mint? quantum-sec-token initial-supply contract-owner))
    (ok true)
  )
)

;; Register a new quantum-resistant algorithm
(define-public (register-algorithm
  (name (string-ascii 64))
  (algorithm-type (string-ascii 32))
  (security-level uint)
  (threat-resistance-score uint))
  (let
    (
      (algorithm-id (+ (var-get total-algorithms-registered) u1))
    )
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (<= security-level security-level-quantum-resistant) err-invalid-algorithm)
    (asserts! (<= threat-resistance-score u100) err-invalid-algorithm)

    (map-set quantum-algorithms
      { algorithm-id: algorithm-id }
      {
        name: name,
        algorithm-type: algorithm-type,
        security-level: security-level,
        registered-by: tx-sender,
        registered-at: stacks-block-height,
        is-active: true,
        threat-resistance-score: threat-resistance-score
      }
    )

    (var-set total-algorithms-registered algorithm-id)
    (ok algorithm-id)
  )
)

;; Initiate a cryptographic transition
(define-public (initiate-transition (from-algorithm-id uint) (to-algorithm-id uint))
  (let
    (
      (transition-id (+ (var-get total-transitions) u1))
      (from-algo (unwrap! (map-get? quantum-algorithms { algorithm-id: from-algorithm-id }) err-not-found))
      (to-algo (unwrap! (map-get? quantum-algorithms { algorithm-id: to-algorithm-id }) err-not-found))
    )
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (get is-active to-algo) err-invalid-algorithm)

    (map-set crypto-transitions
      { transition-id: transition-id }
      {
        from-algorithm: from-algorithm-id,
        to-algorithm: to-algorithm-id,
        initiated-by: tx-sender,
        initiated-at: stacks-block-height,
        completed-at: none,
        status: status-in-progress,
        success-rate: u0
      }
    )

    (var-set total-transitions transition-id)
    (ok transition-id)
  )
)

;; Complete a cryptographic transition
(define-public (complete-transition (transition-id uint) (success-rate uint))
  (let
    (
      (transition (unwrap! (map-get? crypto-transitions { transition-id: transition-id }) err-not-found))
    )
    (asserts! (is-eq (get initiated-by transition) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status transition) status-in-progress) err-invalid-status)
    (asserts! (<= success-rate u100) err-invalid-status)

    (map-set crypto-transitions
      { transition-id: transition-id }
      (merge transition {
        completed-at: (some stacks-block-height),
        status: (if (>= success-rate u80) status-completed status-failed),
        success-rate: success-rate
      })
    )

    (ok true)
  )
)

;; Log a cyber defense metric
(define-public (log-defense-metric
  (metric-id uint)
  (threat-type (string-ascii 32))
  (severity uint)
  (algorithm-used uint))
  (begin
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (<= severity u10) err-invalid-status)
    (asserts! (is-some (map-get? quantum-algorithms { algorithm-id: algorithm-used })) err-not-found)

    (map-set defense-metrics
      { entity: tx-sender, metric-id: metric-id }
      {
        threat-type: threat-type,
        severity: severity,
        detected-at: stacks-block-height,
        mitigated: false,
        algorithm-used: algorithm-used
      }
    )

    (var-set total-threats-detected (+ (var-get total-threats-detected) u1))
    (ok true)
  )
)

;; Mark a threat as mitigated
(define-public (mitigate-threat (metric-id uint))
  (let
    (
      (metric (unwrap! (map-get? defense-metrics { entity: tx-sender, metric-id: metric-id }) err-not-found))
    )
    (map-set defense-metrics
      { entity: tx-sender, metric-id: metric-id }
      (merge metric { mitigated: true })
    )
    (ok true)
  )
)

;; Certify an algorithm
(define-public (certify-algorithm
  (algorithm-id uint)
  (certification-type (string-ascii 32))
  (expiry-blocks uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? quantum-algorithms { algorithm-id: algorithm-id })) err-not-found)

    (map-set algorithm-certifications
      { algorithm-id: algorithm-id, certification-type: certification-type }
      {
        certified: true,
        certified-at: stacks-block-height,
        expiry: (+ stacks-block-height expiry-blocks)
      }
    )
    (ok true)
  )
)

;; Deactivate an algorithm
(define-public (deactivate-algorithm (algorithm-id uint))
  (let
    (
      (algorithm (unwrap! (map-get? quantum-algorithms { algorithm-id: algorithm-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    (map-set quantum-algorithms
      { algorithm-id: algorithm-id }
      (merge algorithm { is-active: false })
    )
    (ok true)
  )
)

;; Authorize an operator
(define-public (authorize-operator (operator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-operators
      { operator: operator }
      { authorized: true }
    )
    (ok true)
  )
)

;; Revoke operator authorization
(define-public (revoke-operator (operator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-operators
      { operator: operator }
      { authorized: false }
    )
    (ok true)
  )
)

;; Transfer tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-unauthorized)
    (try! (ft-transfer? quantum-sec-token amount sender recipient))
    (ok true)
  )
)

;; Pause contract
(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused true)
    (ok true)
  )
)

;; Unpause contract
(define-public (unpause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused false)
    (ok true)
  )
)

;; read only functions
;;

;; Get algorithm details
(define-read-only (get-algorithm (algorithm-id uint))
  (map-get? quantum-algorithms { algorithm-id: algorithm-id })
)

;; Get transition details
(define-read-only (get-transition (transition-id uint))
  (map-get? crypto-transitions { transition-id: transition-id })
)

;; Get defense metric
(define-read-only (get-defense-metric (entity principal) (metric-id uint))
  (map-get? defense-metrics { entity: entity, metric-id: metric-id })
)

;; Get algorithm certification
(define-read-only (get-certification (algorithm-id uint) (certification-type (string-ascii 32)))
  (map-get? algorithm-certifications { algorithm-id: algorithm-id, certification-type: certification-type })
)

;; Check if certification is valid
(define-read-only (is-certification-valid (algorithm-id uint) (certification-type (string-ascii 32)))
  (match (map-get? algorithm-certifications { algorithm-id: algorithm-id, certification-type: certification-type })
    cert (and (get certified cert) (> (get expiry cert) stacks-block-height))
    false
  )
)

;; Get total algorithms registered
(define-read-only (get-total-algorithms)
  (var-get total-algorithms-registered)
)

;; Get total transitions
(define-read-only (get-total-transitions)
  (var-get total-transitions)
)

;; Get total threats detected
(define-read-only (get-total-threats)
  (var-get total-threats-detected)
)

;; Check if contract is paused
(define-read-only (is-paused)
  (var-get contract-paused)
)

;; Check if operator is authorized
(define-read-only (is-operator-authorized (operator principal))
  (default-to false (get authorized (map-get? authorized-operators { operator: operator })))
)

;; Get token balance
(define-read-only (get-balance (account principal))
  (ok (ft-get-balance quantum-sec-token account))
)

;; Get token supply
(define-read-only (get-total-supply)
  (ok (ft-get-supply quantum-sec-token))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  contract-owner
)

;; private functions
;;

;; Helper function to validate security level
(define-private (is-valid-security-level (level uint))
  (and (>= level security-level-low) (<= level security-level-quantum-resistant))
)
