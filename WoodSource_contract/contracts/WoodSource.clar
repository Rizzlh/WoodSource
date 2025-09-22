
;; title: WoodSource
;; version: 1.0.0
;; summary: Supply chain tracking smart contract for timber origin and sustainable forestry verification
;; description: WoodSource enables transparent tracking of timber from forest to market, ensuring sustainable practices and verifiable supply chains

;; Error constants
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-BATCH (err u103))
(define-constant ERR-INVALID-CERTIFICATION (err u104))
(define-constant ERR-TRANSFER-FAILED (err u105))

;; Contract owner
(define-data-var contract-owner principal tx-sender)

;; Auto-incrementing IDs
(define-data-var next-supplier-id uint u1)
(define-data-var next-batch-id uint u1)
(define-data-var next-transfer-id uint u1)

;; Data structures

;; Supplier information
(define-map suppliers
  { supplier-id: uint }
  {
    name: (string-ascii 100),
    location: (string-ascii 200),
    contact: (string-ascii 100),
    registration-date: uint,
    is-verified: bool,
    sustainability-score: uint
  }
)

;; Principal to supplier ID mapping
(define-map supplier-principals
  { principal: principal }
  { supplier-id: uint }
)

;; Timber batch information
(define-map timber-batches
  { batch-id: uint }
  {
    supplier-id: uint,
    tree-species: (string-ascii 50),
    harvest-date: uint,
    forest-location: (string-ascii 200),
    volume-cubic-meters: uint,
    current-owner: principal,
    certification-level: uint, ;; 1-5 scale
    is-sustainable: bool,
    creation-date: uint
  }
)

;; Supply chain transfers
(define-map transfers
  { transfer-id: uint }
  {
    batch-id: uint,
    from-owner: principal,
    to-owner: principal,
    transfer-date: uint,
    location: (string-ascii 200),
    notes: (string-ascii 300)
  }
)

;; Sustainability certifications
(define-map certifications
  { batch-id: uint, cert-type: (string-ascii 50) }
  {
    issuer: principal,
    issue-date: uint,
    expiry-date: uint,
    is-valid: bool,
    certification-data: (string-ascii 500)
  }
)

;; Audit records
(define-map audit-records
  { batch-id: uint, audit-id: uint }
  {
    auditor: principal,
    audit-date: uint,
    findings: (string-ascii 1000),
    compliance-score: uint,
    recommendations: (string-ascii 1000)
  }
)

;; Public functions

;; Register a new timber supplier
(define-public (register-supplier (name (string-ascii 100)) (location (string-ascii 200)) (contact (string-ascii 100)))
  (let ((supplier-id (var-get next-supplier-id)))
    (asserts! (is-none (map-get? supplier-principals { principal: tx-sender })) ERR-ALREADY-EXISTS)
    (map-set suppliers
      { supplier-id: supplier-id }
      {
        name: name,
        location: location,
        contact: contact,
        registration-date: block-height,
        is-verified: false,
        sustainability-score: u0
      }
    )
    (map-set supplier-principals
      { principal: tx-sender }
      { supplier-id: supplier-id }
    )
    (var-set next-supplier-id (+ supplier-id u1))
    (ok supplier-id)
  )
)

;; Verify a supplier (only contract owner)
(define-public (verify-supplier (supplier-id uint) (sustainability-score uint))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-UNAUTHORIZED)
    (match (map-get? suppliers { supplier-id: supplier-id })
      supplier-data
      (begin
        (map-set suppliers
          { supplier-id: supplier-id }
          (merge supplier-data { is-verified: true, sustainability-score: sustainability-score })
        )
        (ok true)
      )
      ERR-NOT-FOUND
    )
  )
)

;; Create a new timber batch
(define-public (create-timber-batch
  (tree-species (string-ascii 50))
  (harvest-date uint)
  (forest-location (string-ascii 200))
  (volume-cubic-meters uint)
  (certification-level uint)
  (is-sustainable bool)
)
  (let ((batch-id (var-get next-batch-id)))
    (match (map-get? supplier-principals { principal: tx-sender })
      supplier-info
      (begin
        (asserts! (<= certification-level u5) ERR-INVALID-CERTIFICATION)
        (map-set timber-batches
          { batch-id: batch-id }
          {
            supplier-id: (get supplier-id supplier-info),
            tree-species: tree-species,
            harvest-date: harvest-date,
            forest-location: forest-location,
            volume-cubic-meters: volume-cubic-meters,
            current-owner: tx-sender,
            certification-level: certification-level,
            is-sustainable: is-sustainable,
            creation-date: block-height
          }
        )
        (var-set next-batch-id (+ batch-id u1))
        (ok batch-id)
      )
      ERR-UNAUTHORIZED
    )
  )
)

;; Transfer timber batch ownership
(define-public (transfer-batch (batch-id uint) (to-owner principal) (location (string-ascii 200)) (notes (string-ascii 300)))
  (let ((transfer-id (var-get next-transfer-id)))
    (match (map-get? timber-batches { batch-id: batch-id })
      batch-data
      (begin
        (asserts! (is-eq tx-sender (get current-owner batch-data)) ERR-UNAUTHORIZED)
        (map-set timber-batches
          { batch-id: batch-id }
          (merge batch-data { current-owner: to-owner })
        )
        (map-set transfers
          { transfer-id: transfer-id }
          {
            batch-id: batch-id,
            from-owner: tx-sender,
            to-owner: to-owner,
            transfer-date: block-height,
            location: location,
            notes: notes
          }
        )
        (var-set next-transfer-id (+ transfer-id u1))
        (ok transfer-id)
      )
      ERR-NOT-FOUND
    )
  )
)

;; Add sustainability certification
(define-public (add-certification
  (batch-id uint)
  (cert-type (string-ascii 50))
  (expiry-date uint)
  (certification-data (string-ascii 500))
)
  (begin
    (asserts! (is-some (map-get? timber-batches { batch-id: batch-id })) ERR-INVALID-BATCH)
    (map-set certifications
      { batch-id: batch-id, cert-type: cert-type }
      {
        issuer: tx-sender,
        issue-date: block-height,
        expiry-date: expiry-date,
        is-valid: true,
        certification-data: certification-data
      }
    )
    (ok true)
  )
)

;; Revoke certification (only issuer or contract owner)
(define-public (revoke-certification (batch-id uint) (cert-type (string-ascii 50)))
  (match (map-get? certifications { batch-id: batch-id, cert-type: cert-type })
    cert-data
    (begin
      (asserts! (or (is-eq tx-sender (get issuer cert-data)) (is-eq tx-sender (var-get contract-owner))) ERR-UNAUTHORIZED)
      (map-set certifications
        { batch-id: batch-id, cert-type: cert-type }
        (merge cert-data { is-valid: false })
      )
      (ok true)
    )
    ERR-NOT-FOUND
  )
)

;; Add audit record
(define-public (add-audit-record
  (batch-id uint)
  (audit-id uint)
  (findings (string-ascii 1000))
  (compliance-score uint)
  (recommendations (string-ascii 1000))
)
  (begin
    (asserts! (is-some (map-get? timber-batches { batch-id: batch-id })) ERR-INVALID-BATCH)
    (asserts! (<= compliance-score u100) ERR-INVALID-CERTIFICATION)
    (map-set audit-records
      { batch-id: batch-id, audit-id: audit-id }
      {
        auditor: tx-sender,
        audit-date: block-height,
        findings: findings,
        compliance-score: compliance-score,
        recommendations: recommendations
      }
    )
    (ok true)
  )
)

;; Read-only functions

;; Get supplier information
(define-read-only (get-supplier (supplier-id uint))
  (map-get? suppliers { supplier-id: supplier-id })
)

;; Get supplier by principal
(define-read-only (get-supplier-by-principal (principal-addr principal))
  (match (map-get? supplier-principals { principal: principal-addr })
    supplier-info (map-get? suppliers { supplier-id: (get supplier-id supplier-info) })
    none
  )
)

;; Get timber batch information
(define-read-only (get-timber-batch (batch-id uint))
  (map-get? timber-batches { batch-id: batch-id })
)

;; Get transfer information
(define-read-only (get-transfer (transfer-id uint))
  (map-get? transfers { transfer-id: transfer-id })
)

;; Get certification information
(define-read-only (get-certification (batch-id uint) (cert-type (string-ascii 50)))
  (map-get? certifications { batch-id: batch-id, cert-type: cert-type })
)

;; Get audit record
(define-read-only (get-audit-record (batch-id uint) (audit-id uint))
  (map-get? audit-records { batch-id: batch-id, audit-id: audit-id })
)

;; Get batch ownership history (simplified - returns current owner)
(define-read-only (get-batch-owner (batch-id uint))
  (match (map-get? timber-batches { batch-id: batch-id })
    batch-data (some (get current-owner batch-data))
    none
  )
)

;; Check if batch is sustainably certified
(define-read-only (is-sustainably-certified (batch-id uint))
  (match (map-get? timber-batches { batch-id: batch-id })
    batch-data (get is-sustainable batch-data)
    false
  )
)

;; Get next available IDs
(define-read-only (get-next-supplier-id)
  (var-get next-supplier-id)
)

(define-read-only (get-next-batch-id)
  (var-get next-batch-id)
)

(define-read-only (get-next-transfer-id)
  (var-get next-transfer-id)
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (var-get contract-owner)
)
