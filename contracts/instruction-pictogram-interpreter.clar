;; Instruction Pictogram Interpreter
;; Converts smug stick-figure diagrams into actionable ambiguity

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-invalid-step (err u204))
(define-constant err-invalid-difficulty (err u205))
(define-constant err-max-steps-exceeded (err u206))

;; Data Variables
(define-data-var total-instructions uint u0)
(define-data-var total-interpreters uint u0)
(define-data-var interpretation-enabled bool true)

;; Data Maps

;; Main instruction set storage
(define-map instruction-sets
  { instruction-id: uint }
  {
    creator: principal,
    title: (string-ascii 100),
    product-name: (string-ascii 100),
    total-steps: uint,
    difficulty-level: uint,
    required-key-size: uint,
    estimated-time-minutes: uint,
    ambiguity-score: uint,
    created-at: uint,
    last-updated: uint
  }
)

;; Individual pictogram steps
(define-map instruction-steps
  { instruction-id: uint, step-number: uint }
  {
    pictogram-hash: (buff 32),
    description: (string-ascii 200),
    tool-required: (string-ascii 50),
    confusion-rating: uint,
    completion-count: uint,
    failure-count: uint
  }
)

;; User interpretations and attempts
(define-map user-interpretations
  { user: principal, instruction-id: uint }
  {
    attempts: uint,
    completed: bool,
    current-step: uint,
    started-at: uint,
    completed-at: uint,
    frustration-level: uint
  }
)

;; Tracks ambiguity reports
(define-map ambiguity-reports
  { instruction-id: uint, step-number: uint, reporter: principal }
  {
    reported-at: uint,
    ambiguity-description: (string-ascii 200),
    suggested-clarification: (string-ascii 200)
  }
)

;; Interpretation statistics
(define-map interpretation-stats
  { instruction-id: uint }
  {
    total-attempts: uint,
    successful-completions: uint,
    average-time-minutes: uint,
    total-ambiguity-reports: uint
  }
)

;; Creator registry
(define-map instruction-creators
  { creator: principal }
  { instruction-count: uint, total-ambiguity-score: uint }
)

;; Read-only functions

(define-read-only (get-instruction-set (instruction-id uint))
  (ok (map-get? instruction-sets { instruction-id: instruction-id }))
)

(define-read-only (get-instruction-step (instruction-id uint) (step-number uint))
  (ok (map-get? instruction-steps { instruction-id: instruction-id, step-number: step-number }))
)

(define-read-only (get-user-interpretation (user principal) (instruction-id uint))
  (ok (map-get? user-interpretations { user: user, instruction-id: instruction-id }))
)

(define-read-only (get-interpretation-stats (instruction-id uint))
  (ok (map-get? interpretation-stats { instruction-id: instruction-id }))
)

(define-read-only (get-ambiguity-report (instruction-id uint) (step-number uint) (reporter principal))
  (ok (map-get? ambiguity-reports { instruction-id: instruction-id, step-number: step-number, reporter: reporter }))
)

(define-read-only (get-creator-stats (creator principal))
  (ok (map-get? instruction-creators { creator: creator }))
)

(define-read-only (get-total-instructions)
  (ok (var-get total-instructions))
)

(define-read-only (is-interpretation-enabled)
  (ok (var-get interpretation-enabled))
)

(define-read-only (calculate-ambiguity-percentage (instruction-id uint))
  (match (map-get? instruction-sets { instruction-id: instruction-id })
    instruction-data
      (let ((ambiguity-score (get ambiguity-score instruction-data)))
        (ok (if (<= ambiguity-score u100) ambiguity-score u100))
      )
    err-not-found
  )
)

;; Public functions

(define-public (create-instruction-set 
  (title (string-ascii 100))
  (product-name (string-ascii 100))
  (required-key-size uint)
  (estimated-time-minutes uint)
  (difficulty-level uint)
)
  (let
    (
      (instruction-id (+ (var-get total-instructions) u1))
      (creator tx-sender)
      (creator-stats (default-to { instruction-count: u0, total-ambiguity-score: u0 }
        (map-get? instruction-creators { creator: creator })))
    )
    ;; Validation
    (asserts! (var-get interpretation-enabled) err-unauthorized)
    (asserts! (and (>= difficulty-level u1) (<= difficulty-level u10)) err-invalid-difficulty)
    
    ;; Create instruction set
    (map-set instruction-sets
      { instruction-id: instruction-id }
      {
        creator: creator,
        title: title,
        product-name: product-name,
        total-steps: u0,
        difficulty-level: difficulty-level,
        required-key-size: required-key-size,
        estimated-time-minutes: estimated-time-minutes,
        ambiguity-score: u50,
        created-at: stacks-block-height,
        last-updated: stacks-block-height
      }
    )
    
    ;; Initialize stats
    (map-set interpretation-stats
      { instruction-id: instruction-id }
      {
        total-attempts: u0,
        successful-completions: u0,
        average-time-minutes: u0,
        total-ambiguity-reports: u0
      }
    )
    
    ;; Update creator stats
    (map-set instruction-creators
      { creator: creator }
      {
        instruction-count: (+ (get instruction-count creator-stats) u1),
        total-ambiguity-score: (get total-ambiguity-score creator-stats)
      }
    )
    
    ;; Update totals
    (var-set total-instructions instruction-id)
    (if (is-eq (get instruction-count creator-stats) u0)
      (var-set total-interpreters (+ (var-get total-interpreters) u1))
      true
    )
    
    (ok instruction-id)
  )
)

(define-public (add-instruction-step
  (instruction-id uint)
  (pictogram-hash (buff 32))
  (description (string-ascii 200))
  (tool-required (string-ascii 50))
  (confusion-rating uint)
)
  (let
    (
      (instruction-data (unwrap! (map-get? instruction-sets { instruction-id: instruction-id }) err-not-found))
      (current-steps (get total-steps instruction-data))
      (step-number (+ current-steps u1))
    )
    ;; Validation
    (asserts! (is-eq tx-sender (get creator instruction-data)) err-unauthorized)
    (asserts! (<= step-number u50) err-max-steps-exceeded)
    (asserts! (<= confusion-rating u10) err-invalid-step)
    
    ;; Add step
    (map-set instruction-steps
      { instruction-id: instruction-id, step-number: step-number }
      {
        pictogram-hash: pictogram-hash,
        description: description,
        tool-required: tool-required,
        confusion-rating: confusion-rating,
        completion-count: u0,
        failure-count: u0
      }
    )
    
    ;; Update instruction set
    (map-set instruction-sets
      { instruction-id: instruction-id }
      (merge instruction-data {
        total-steps: step-number,
        last-updated: stacks-block-height,
        ambiguity-score: (+ (get ambiguity-score instruction-data) confusion-rating)
      })
    )
    
    (ok step-number)
  )
)

(define-public (start-interpretation (instruction-id uint))
  (let
    (
      (instruction-data (unwrap! (map-get? instruction-sets { instruction-id: instruction-id }) err-not-found))
      (user tx-sender)
      (existing-interpretation (map-get? user-interpretations { user: user, instruction-id: instruction-id }))
    )
    (asserts! (var-get interpretation-enabled) err-unauthorized)
    
    (match existing-interpretation
      existing
        ;; Update existing interpretation
        (begin
          (map-set user-interpretations
            { user: user, instruction-id: instruction-id }
            (merge existing {
              attempts: (+ (get attempts existing) u1),
              current-step: u1,
              started-at: stacks-block-height
            })
          )
          (ok true)
        )
      ;; Create new interpretation
      (begin
        (map-set user-interpretations
          { user: user, instruction-id: instruction-id }
          {
            attempts: u1,
            completed: false,
            current-step: u1,
            started-at: stacks-block-height,
            completed-at: u0,
            frustration-level: u0
          }
        )
        
        ;; Update stats
        (let ((stats (unwrap! (map-get? interpretation-stats { instruction-id: instruction-id }) err-not-found)))
          (map-set interpretation-stats
            { instruction-id: instruction-id }
            (merge stats { total-attempts: (+ (get total-attempts stats) u1) })
          )
        )
        (ok true)
      )
    )
  )
)

(define-public (complete-step (instruction-id uint) (step-number uint) (success bool))
  (let
    (
      (user tx-sender)
      (interpretation (unwrap! (map-get? user-interpretations { user: user, instruction-id: instruction-id }) err-not-found))
      (step-data (unwrap! (map-get? instruction-steps { instruction-id: instruction-id, step-number: step-number }) err-not-found))
    )
    (asserts! (is-eq (get current-step interpretation) step-number) err-invalid-step)
    
    ;; Update step stats
    (map-set instruction-steps
      { instruction-id: instruction-id, step-number: step-number }
      (merge step-data {
        completion-count: (if success (+ (get completion-count step-data) u1) (get completion-count step-data)),
        failure-count: (if success (get failure-count step-data) (+ (get failure-count step-data) u1))
      })
    )
    
    ;; Update user interpretation
    (map-set user-interpretations
      { user: user, instruction-id: instruction-id }
      (merge interpretation {
        current-step: (+ step-number u1),
        frustration-level: (if success (get frustration-level interpretation) (+ (get frustration-level interpretation) u1))
      })
    )
    
    (ok true)
  )
)

(define-public (complete-interpretation (instruction-id uint))
  (let
    (
      (user tx-sender)
      (interpretation (unwrap! (map-get? user-interpretations { user: user, instruction-id: instruction-id }) err-not-found))
      (stats (unwrap! (map-get? interpretation-stats { instruction-id: instruction-id }) err-not-found))
    )
    ;; Mark as completed
    (map-set user-interpretations
      { user: user, instruction-id: instruction-id }
      (merge interpretation {
        completed: true,
        completed-at: stacks-block-height
      })
    )
    
    ;; Update stats
    (map-set interpretation-stats
      { instruction-id: instruction-id }
      (merge stats {
        successful-completions: (+ (get successful-completions stats) u1)
      })
    )
    
    (ok true)
  )
)

(define-public (report-ambiguity
  (instruction-id uint)
  (step-number uint)
  (ambiguity-description (string-ascii 200))
  (suggested-clarification (string-ascii 200))
)
  (let
    (
      (reporter tx-sender)
      (stats (unwrap! (map-get? interpretation-stats { instruction-id: instruction-id }) err-not-found))
    )
    ;; Record ambiguity report
    (map-set ambiguity-reports
      { instruction-id: instruction-id, step-number: step-number, reporter: reporter }
      {
        reported-at: stacks-block-height,
        ambiguity-description: ambiguity-description,
        suggested-clarification: suggested-clarification
      }
    )
    
    ;; Update stats
    (map-set interpretation-stats
      { instruction-id: instruction-id }
      (merge stats {
        total-ambiguity-reports: (+ (get total-ambiguity-reports stats) u1)
      })
    )
    
    (ok true)
  )
)

(define-public (toggle-interpretation-status)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set interpretation-enabled (not (var-get interpretation-enabled)))
    (ok (var-get interpretation-enabled))
  )
)

(define-public (update-ambiguity-score (instruction-id uint) (new-score uint))
  (let
    (
      (instruction-data (unwrap! (map-get? instruction-sets { instruction-id: instruction-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get creator instruction-data)) err-unauthorized)
    (asserts! (<= new-score u100) err-invalid-step)
    
    (map-set instruction-sets
      { instruction-id: instruction-id }
      (merge instruction-data {
        ambiguity-score: new-score,
        last-updated: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; title: instruction-pictogram-interpreter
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

