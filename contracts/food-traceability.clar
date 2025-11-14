;; Food Traceability System
;; A blockchain-based solution for tracking food products from farm to table

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-not-found (err u103))
(define-constant err-invalid-participant (err u104))
(define-constant err-invalid-product (err u105))
(define-constant err-invalid-batch (err u106))
(define-constant err-participant-not-active (err u107))
(define-constant err-invalid-quality-score (err u108))
(define-constant err-invalid-temperature (err u109))
(define-constant err-product-recalled (err u110))

;; Data Variables
(define-data-var product-id-nonce uint u0)
(define-data-var event-id-nonce uint u0)
(define-data-var quality-record-id-nonce uint u0)
(define-data-var batch-id-nonce uint u0)

;; Participant roles
(define-constant role-farmer u1)
(define-constant role-processor u2)
(define-constant role-distributor u3)
(define-constant role-retailer u4)
(define-constant role-inspector u5)

;; Data Maps

;; Participants in the supply chain
(define-map participants
  principal
  {
    name: (string-ascii 100),
    role: uint,
    active: bool,
    registered-at: uint,
    location: (string-ascii 100),
    certification: (optional (string-ascii 100))
  }
)

;; Products registered in the system
(define-map products
  uint
  {
    product-code: (string-ascii 50),
    name: (string-ascii 100),
    product-type: (string-ascii 50),
    origin-farm: (string-ascii 100),
    origin-location: (string-ascii 100),
    producer: principal,
    production-date: uint,
    expiry-date: uint,
    batch-id: uint,
    current-handler: principal,
    current-location: (string-ascii 100),
    status: (string-ascii 20),
    organic-certified: bool,
    recalled: bool,
    created-at: uint
  }
)

;; Supply chain events for each product
(define-map supply-chain-events
  uint
  {
    product-id: uint,
    event-type: (string-ascii 20),
    from-handler: principal,
    to-handler: principal,
    from-location: (string-ascii 100),
    to-location: (string-ascii 100),
    timestamp: uint,
    temperature: (optional int),
    notes: (optional (string-ascii 200))
  }
)

;; Quality records for products
(define-map quality-records
  uint
  {
    product-id: uint,
    inspector: principal,
    quality-score: uint,
    temperature-min: int,
    temperature-max: int,
    passed: bool,
    certification-type: (string-ascii 50),
    inspection-date: uint,
    notes: (string-ascii 200)
  }
)

;; Batches for grouping products
(define-map batches
  uint
  {
    batch-code: (string-ascii 50),
    producer: principal,
    product-type: (string-ascii 50),
    production-date: uint,
    total-quantity: uint,
    current-quantity: uint,
    origin-location: (string-ascii 100),
    status: (string-ascii 20)
  }
)

;; Mapping product IDs to their event history
(define-map product-events-list
  uint
  (list 100 uint)
)

;; Mapping product IDs to their quality records
(define-map product-quality-list
  uint
  (list 50 uint)
)

;; Mapping batch IDs to product IDs
(define-map batch-products
  uint
  (list 100 uint)
)

;; Read-only functions

(define-read-only (get-participant (participant principal))
  (map-get? participants participant)
)

(define-read-only (get-product (product-id uint))
  (map-get? products product-id)
)

(define-read-only (get-supply-chain-event (event-id uint))
  (map-get? supply-chain-events event-id)
)

(define-read-only (get-quality-record (record-id uint))
  (map-get? quality-records record-id)
)

(define-read-only (get-batch (batch-id uint))
  (map-get? batches batch-id)
)

(define-read-only (get-product-event-history (product-id uint))
  (default-to (list) (map-get? product-events-list product-id))
)

(define-read-only (get-product-quality-history (product-id uint))
  (default-to (list) (map-get? product-quality-list product-id))
)

(define-read-only (get-batch-products-list (batch-id uint))
  (default-to (list) (map-get? batch-products batch-id))
)

(define-read-only (is-participant-active (participant principal))
  (match (map-get? participants participant)
    participant-data (get active participant-data)
    false
  )
)

(define-read-only (verify-product-authenticity (product-id uint))
  (match (map-get? products product-id)
    product-data
      (ok {
        exists: true,
        producer: (get producer product-data),
        origin-farm: (get origin-farm product-data),
        production-date: (get production-date product-data),
        recalled: (get recalled product-data),
        organic-certified: (get organic-certified product-data)
      })
    (err err-not-found)
  )
)

(define-read-only (trace-product-origin (product-id uint))
  (match (map-get? products product-id)
    product-data
      (ok {
        origin-farm: (get origin-farm product-data),
        origin-location: (get origin-location product-data),
        producer: (get producer product-data),
        production-date: (get production-date product-data),
        batch-id: (get batch-id product-data)
      })
    (err err-not-found)
  )
)

(define-read-only (get-current-product-id)
  (var-get product-id-nonce)
)

(define-read-only (get-current-batch-id)
  (var-get batch-id-nonce)
)

;; Private functions

(define-private (add-event-to-product-history (product-id uint) (event-id uint))
  (let
    (
      (current-events (default-to (list) (map-get? product-events-list product-id)))
    )
    (map-set product-events-list product-id (unwrap-panic (as-max-len? (append current-events event-id) u100)))
  )
)

(define-private (add-quality-to-product-history (product-id uint) (quality-id uint))
  (let
    (
      (current-quality (default-to (list) (map-get? product-quality-list product-id)))
    )
    (map-set product-quality-list product-id (unwrap-panic (as-max-len? (append current-quality quality-id) u50)))
  )
)

(define-private (add-product-to-batch (batch-id uint) (product-id uint))
  (let
    (
      (current-products (default-to (list) (map-get? batch-products batch-id)))
    )
    (map-set batch-products batch-id (unwrap-panic (as-max-len? (append current-products product-id) u100)))
  )
)

;; Public functions

(define-public (register-participant
  (participant principal)
  (name (string-ascii 100))
  (role uint)
  (location (string-ascii 100))
  (certification (optional (string-ascii 100)))
  )
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? participants participant)) err-already-exists)
    (asserts! (and (>= role u1) (<= role u5)) err-invalid-participant)
    (ok (map-set participants participant
      {
        name: name,
        role: role,
        active: true,
        registered-at: stacks-block-height,
        location: location,
        certification: certification
      }
    ))
  )
)

(define-public (update-participant-status (participant principal) (active bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? participants participant)) err-not-found)
    (match (map-get? participants participant)
      participant-data
        (ok (map-set participants participant (merge participant-data { active: active })))
      err-not-found
    )
  )
)

(define-public (create-batch
  (batch-code (string-ascii 50))
  (product-type (string-ascii 50))
  (production-date uint)
  (total-quantity uint)
  (origin-location (string-ascii 100))
  )
  (let
    (
      (batch-id (+ (var-get batch-id-nonce) u1))
    )
    (asserts! (is-participant-active tx-sender) err-participant-not-active)
    (map-set batches batch-id
      {
        batch-code: batch-code,
        producer: tx-sender,
        product-type: product-type,
        production-date: production-date,
        total-quantity: total-quantity,
        current-quantity: u0,
        origin-location: origin-location,
        status: "active"
      }
    )
    (var-set batch-id-nonce batch-id)
    (ok batch-id)
  )
)

(define-public (register-product
  (product-code (string-ascii 50))
  (name (string-ascii 100))
  (product-type (string-ascii 50))
  (origin-farm (string-ascii 100))
  (origin-location (string-ascii 100))
  (production-date uint)
  (expiry-date uint)
  (batch-id uint)
  (organic-certified bool)
  )
  (let
    (
      (product-id (+ (var-get product-id-nonce) u1))
    )
    (asserts! (is-participant-active tx-sender) err-participant-not-active)
    (asserts! (is-some (map-get? batches batch-id)) err-invalid-batch)
    (map-set products product-id
      {
        product-code: product-code,
        name: name,
        product-type: product-type,
        origin-farm: origin-farm,
        origin-location: origin-location,
        producer: tx-sender,
        production-date: production-date,
        expiry-date: expiry-date,
        batch-id: batch-id,
        current-handler: tx-sender,
        current-location: origin-location,
        status: "registered",
        organic-certified: organic-certified,
        recalled: false,
        created-at: stacks-block-height
      }
    )
    (add-product-to-batch batch-id product-id)
    (match (map-get? batches batch-id)
      batch-data
        (map-set batches batch-id (merge batch-data { current-quantity: (+ (get current-quantity batch-data) u1) }))
      false
    )
    (var-set product-id-nonce product-id)
    (ok product-id)
  )
)

(define-public (record-supply-chain-event
  (product-id uint)
  (event-type (string-ascii 20))
  (to-handler principal)
  (to-location (string-ascii 100))
  (temperature (optional int))
  (notes (optional (string-ascii 200)))
  )
  (let
    (
      (event-id (+ (var-get event-id-nonce) u1))
      (product (unwrap! (map-get? products product-id) err-invalid-product))
    )
    (asserts! (is-participant-active tx-sender) err-participant-not-active)
    (asserts! (is-participant-active to-handler) err-invalid-participant)
    (asserts! (is-eq (get current-handler product) tx-sender) err-not-authorized)
    (asserts! (not (get recalled product)) err-product-recalled)
    (map-set supply-chain-events event-id
      {
        product-id: product-id,
        event-type: event-type,
        from-handler: tx-sender,
        to-handler: to-handler,
        from-location: (get current-location product),
        to-location: to-location,
        timestamp: stacks-block-height,
        temperature: temperature,
        notes: notes
      }
    )
    (map-set products product-id (merge product
      {
        current-handler: to-handler,
        current-location: to-location,
        status: event-type
      }
    ))
    (add-event-to-product-history product-id event-id)
    (var-set event-id-nonce event-id)
    (ok event-id)
  )
)

(define-public (add-quality-record
  (product-id uint)
  (quality-score uint)
  (temperature-min int)
  (temperature-max int)
  (passed bool)
  (certification-type (string-ascii 50))
  (notes (string-ascii 200))
  )
  (let
    (
      (quality-id (+ (var-get quality-record-id-nonce) u1))
      (product (unwrap! (map-get? products product-id) err-invalid-product))
      (participant (unwrap! (map-get? participants tx-sender) err-invalid-participant))
    )
    (asserts! (is-participant-active tx-sender) err-participant-not-active)
    (asserts! (is-eq (get role participant) role-inspector) err-not-authorized)
    (asserts! (<= quality-score u100) err-invalid-quality-score)
    (asserts! (<= temperature-min temperature-max) err-invalid-temperature)
    (map-set quality-records quality-id
      {
        product-id: product-id,
        inspector: tx-sender,
        quality-score: quality-score,
        temperature-min: temperature-min,
        temperature-max: temperature-max,
        passed: passed,
        certification-type: certification-type,
        inspection-date: stacks-block-height,
        notes: notes
      }
    )
    (add-quality-to-product-history product-id quality-id)
    (var-set quality-record-id-nonce quality-id)
    (ok quality-id)
  )
)

(define-public (update-product-location
  (product-id uint)
  (new-location (string-ascii 100))
  )
  (let
    (
      (product (unwrap! (map-get? products product-id) err-invalid-product))
    )
    (asserts! (is-participant-active tx-sender) err-participant-not-active)
    (asserts! (is-eq (get current-handler product) tx-sender) err-not-authorized)
    (asserts! (not (get recalled product)) err-product-recalled)
    (ok (map-set products product-id (merge product { current-location: new-location })))
  )
)

(define-public (mark-product-recalled (product-id uint))
  (let
    (
      (product (unwrap! (map-get? products product-id) err-invalid-product))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set products product-id (merge product { recalled: true, status: "recalled" })))
  )
)

(define-public (close-batch (batch-id uint))
  (let
    (
      (batch (unwrap! (map-get? batches batch-id) err-invalid-batch))
    )
    (asserts! (is-eq tx-sender (get producer batch)) err-not-authorized)
    (ok (map-set batches batch-id (merge batch { status: "closed" })))
  )
)

(define-public (update-batch-status
  (batch-id uint)
  (new-status (string-ascii 20))
  )
  (let
    (
      (batch (unwrap! (map-get? batches batch-id) err-invalid-batch))
    )
    (asserts! (is-eq tx-sender (get producer batch)) err-not-authorized)
    (ok (map-set batches batch-id (merge batch { status: new-status })))
  )
)

;; title: food-traceability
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

