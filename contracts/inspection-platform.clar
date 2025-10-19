(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u101))
(define-constant ERR_PROPERTY_NOT_FOUND (err u102))

(define-data-var next-property-id uint u1)
(define-data-var next-inspection-id uint u1)

(define-map properties
  { property-id: uint }
  {
    owner: principal,
    address: (string-ascii 200),
    inspector: principal,
    inspection-date: uint,
    overall-condition: (string-ascii 20),
    estimated-repairs: uint
  }
)

(define-map inspection-reports
  { inspection-id: uint }
  {
    property-id: uint,
    inspector: principal,
    findings: (string-ascii 400),
    repair-cost: uint,
    report-date: uint
  }
)

(define-public (register-property (address (string-ascii 200)))
  (let
    (
      (property-id (var-get next-property-id))
    )
    (map-set properties
      { property-id: property-id }
      {
        owner: tx-sender,
        address: address,
        inspector: tx-sender,
        inspection-date: u0,
        overall-condition: "pending",
        estimated-repairs: u0
      }
    )
    (var-set next-property-id (+ property-id u1))
    (ok property-id)
  )
)

(define-public (complete-inspection (property-id uint) (findings (string-ascii 400)) (repair-cost uint) (condition (string-ascii 20)))
  (let
    (
      (property-data (unwrap! (map-get? properties { property-id: property-id }) ERR_PROPERTY_NOT_FOUND))
      (inspection-id (var-get next-inspection-id))
    )
    (asserts! (is-eq (get inspector property-data) tx-sender) ERR_UNAUTHORIZED)
    
    (map-set inspection-reports
      { inspection-id: inspection-id }
      {
        property-id: property-id,
        inspector: tx-sender,
        findings: findings,
        repair-cost: repair-cost,
        report-date: burn-block-height
      }
    )
    
    (map-set properties
      { property-id: property-id }
      (merge property-data {
        inspection-date: burn-block-height,
        overall-condition: condition,
        estimated-repairs: repair-cost
      })
    )
    
    (var-set next-inspection-id (+ inspection-id u1))
    (ok inspection-id)
  )
)

(define-read-only (get-property (property-id uint))
  (map-get? properties { property-id: property-id })
)

(define-read-only (get-inspection-report (inspection-id uint))
  (map-get? inspection-reports { inspection-id: inspection-id })
)

