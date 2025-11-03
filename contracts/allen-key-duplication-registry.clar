;; Allen Key Duplication Registry
;; Ensures you own 14 keys, none of which fit the current bolt

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-size (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-quantity (err u105))

;; Data Variables
(define-data-var total-keys-registered uint u0)
(define-data-var total-owners uint u0)
(define-data-var registry-active bool true)

;; Data Maps
;; Maps key-id to key details
(define-map allen-keys
  { key-id: uint }
  {
    owner: principal,
    size-mm: uint,
    quantity: uint,
    last-used: uint,
    location: (string-ascii 50),
    fits-current-bolt: bool,
    registered-at: uint
  }
)

;; Maps owner to their key count
(define-map owner-key-count
  { owner: principal }
  { count: uint }
)

;; Maps size to list of key-ids (stored as uints for tracking)
(define-map keys-by-size
  { size-mm: uint }
  { key-count: uint }
)

;; Maps owner and size to key-id for quick lookup
(define-map owner-size-registry
  { owner: principal, size-mm: uint }
  { key-id: uint }
)

;; Usage history tracking
(define-map key-usage-history
  { key-id: uint, usage-index: uint }
  {
    used-at: uint,
    project-name: (string-ascii 100),
    success: bool
  }
)

;; Read-only functions

(define-read-only (get-key-details (key-id uint))
  (ok (map-get? allen-keys { key-id: key-id }))
)

(define-read-only (get-owner-key-count (owner principal))
  (default-to { count: u0 }
    (map-get? owner-key-count { owner: owner })
  )
)

(define-read-only (get-keys-by-size-count (size-mm uint))
  (default-to { key-count: u0 }
    (map-get? keys-by-size { size-mm: size-mm })
  )
)

(define-read-only (get-total-keys-registered)
  (ok (var-get total-keys-registered))
)

(define-read-only (get-total-owners)
  (ok (var-get total-owners))
)

(define-read-only (is-registry-active)
  (ok (var-get registry-active))
)

(define-read-only (check-key-fits-bolt (key-id uint))
  (match (map-get? allen-keys { key-id: key-id })
    key-data (ok (get fits-current-bolt key-data))
    err-not-found
  )
)

(define-read-only (get-key-by-owner-and-size (owner principal) (size-mm uint))
  (match (map-get? owner-size-registry { owner: owner, size-mm: size-mm })
    entry (get-key-details (get key-id entry))
    err-not-found
  )
)

(define-read-only (get-usage-history (key-id uint) (usage-index uint))
  (ok (map-get? key-usage-history { key-id: key-id, usage-index: usage-index }))
)

;; Public functions

(define-public (register-allen-key (size-mm uint) (quantity uint) (location (string-ascii 50)))
  (let
    (
      (key-id (+ (var-get total-keys-registered) u1))
      (owner tx-sender)
      (current-count (get count (get-owner-key-count owner)))
      (size-count (get key-count (get-keys-by-size-count size-mm)))
    )
    ;; Validation
    (asserts! (var-get registry-active) err-unauthorized)
    (asserts! (and (>= size-mm u1) (<= size-mm u20)) err-invalid-size)
    (asserts! (and (>= quantity u1) (<= quantity u50)) err-invalid-quantity)
    
    ;; Register the key
    (map-set allen-keys
      { key-id: key-id }
      {
        owner: owner,
        size-mm: size-mm,
        quantity: quantity,
        last-used: u0,
        location: location,
        fits-current-bolt: false,
        registered-at: stacks-block-height
      }
    )
    
    ;; Update owner key count
    (map-set owner-key-count
      { owner: owner }
      { count: (+ current-count u1) }
    )
    
    ;; Update size tracking
    (map-set keys-by-size
      { size-mm: size-mm }
      { key-count: (+ size-count u1) }
    )
    
    ;; Update owner-size registry
    (map-set owner-size-registry
      { owner: owner, size-mm: size-mm }
      { key-id: key-id }
    )
    
    ;; Update total counts
    (var-set total-keys-registered key-id)
    (if (is-eq current-count u0)
      (var-set total-owners (+ (var-get total-owners) u1))
      true
    )
    
    (ok key-id)
  )
)

(define-public (update-key-location (key-id uint) (new-location (string-ascii 50)))
  (let
    (
      (key-data (unwrap! (map-get? allen-keys { key-id: key-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner key-data)) err-unauthorized)
    
    (map-set allen-keys
      { key-id: key-id }
      (merge key-data { location: new-location })
    )
    (ok true)
  )
)

(define-public (mark-key-usage (key-id uint) (project-name (string-ascii 100)) (success bool))
  (let
    (
      (key-data (unwrap! (map-get? allen-keys { key-id: key-id }) err-not-found))
      (usage-index (get last-used key-data))
      (new-usage-index (+ usage-index u1))
    )
    (asserts! (is-eq tx-sender (get owner key-data)) err-unauthorized)
    
    ;; Record usage history
    (map-set key-usage-history
      { key-id: key-id, usage-index: new-usage-index }
      {
        used-at: stacks-block-height,
        project-name: project-name,
        success: success
      }
    )
    
    ;; Update key data
    (map-set allen-keys
      { key-id: key-id }
      (merge key-data { 
        last-used: new-usage-index,
        fits-current-bolt: success
      })
    )
    
    (ok new-usage-index)
  )
)

(define-public (update-key-quantity (key-id uint) (new-quantity uint))
  (let
    (
      (key-data (unwrap! (map-get? allen-keys { key-id: key-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner key-data)) err-unauthorized)
    (asserts! (and (>= new-quantity u1) (<= new-quantity u50)) err-invalid-quantity)
    
    (map-set allen-keys
      { key-id: key-id }
      (merge key-data { quantity: new-quantity })
    )
    (ok true)
  )
)

(define-public (toggle-registry-status)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set registry-active (not (var-get registry-active)))
    (ok (var-get registry-active))
  )
)

;; Administrative function
(define-public (transfer-key-ownership (key-id uint) (new-owner principal))
  (let
    (
      (key-data (unwrap! (map-get? allen-keys { key-id: key-id }) err-not-found))
      (old-owner (get owner key-data))
      (old-owner-count (get count (get-owner-key-count old-owner)))
      (new-owner-count (get count (get-owner-key-count new-owner)))
    )
    (asserts! (is-eq tx-sender old-owner) err-unauthorized)
    
    ;; Update key ownership
    (map-set allen-keys
      { key-id: key-id }
      (merge key-data { owner: new-owner })
    )
    
    ;; Update old owner count
    (map-set owner-key-count
      { owner: old-owner }
      { count: (- old-owner-count u1) }
    )
    
    ;; Update new owner count
    (map-set owner-key-count
      { owner: new-owner }
      { count: (+ new-owner-count u1) }
    )
    
    ;; Update owner-size registry
    (map-delete owner-size-registry { owner: old-owner, size-mm: (get size-mm key-data) })
    (map-set owner-size-registry
      { owner: new-owner, size-mm: (get size-mm key-data) }
      { key-id: key-id }
    )
    
    ;; Update total owners if needed
    (if (is-eq new-owner-count u0)
      (var-set total-owners (+ (var-get total-owners) u1))
      true
    )
    
    (ok true)
  )
)

;; title: allen-key-duplication-registry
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

