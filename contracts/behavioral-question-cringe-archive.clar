;; Behavioral Question Cringe Archive Contract
;; Stores behavioral interview questions and responses for future reference and cringe-worthy replays

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u200))
(define-constant err-invalid-response (err u201))
(define-constant err-response-not-found (err u202))
(define-constant err-invalid-rating (err u203))
(define-constant err-no-responses (err u204))
(define-constant err-invalid-category (err u205))

;; Response quality ratings (1-10 scale)
(define-constant min-rating u1)
(define-constant max-rating u10)

;; Cringe level thresholds
(define-constant cringe-mild u20)
(define-constant cringe-moderate u50)
(define-constant cringe-severe u100)

;; Data Variables
(define-data-var total-responses uint u0)
(define-data-var total-cringe-score uint u0)

;; Data Maps

;; Store individual responses
(define-map response-archive
  { response-id: uint }
  {
    user: principal,
    question: (string-utf8 500),
    response: (string-utf8 1000),
    category: (string-ascii 50),
    quality-rating: uint,
    cringe-factor: uint,
    timestamp: uint,
    interviewer-feedback: (string-utf8 300),
    tags: (string-ascii 100),
    replay-count: uint
  }
)

;; Track user response statistics
(define-map user-response-stats
  { user: principal }
  {
    total-responses: uint,
    average-quality: uint,
    total-cringe-score: uint,
    best-response-id: uint,
    worst-response-id: uint,
    three-am-replay-count: uint,
    categories-covered: uint
  }
)

;; Map categories to response IDs for easy lookup
(define-map category-index
  { category: (string-ascii 50), index: uint }
  { response-id: uint }
)

;; Track category counts
(define-map category-count
  { category: (string-ascii 50) }
  { count: uint }
)

;; Map tags to response IDs
(define-map tag-index
  { tag: (string-ascii 100), index: uint }
  { response-id: uint }
)

;; Track tag usage
(define-map tag-count
  { tag: (string-ascii 100) }
  { count: uint }
)

;; Private Functions

;; Calculate cringe factor based on rating and replay count
(define-private (calculate-cringe-factor (quality-rating uint) (replay-count uint))
  (let
    (
      (quality-inverse (- u11 quality-rating)) ;; Lower quality = higher cringe
      (replay-multiplier (+ u1 replay-count))
    )
    (* quality-inverse replay-multiplier)
  )
)

;; Get cringe level description
(define-private (get-cringe-description (cringe-score uint))
  (if (<= cringe-score cringe-mild)
    "Mildly Awkward"
    (if (<= cringe-score cringe-moderate)
      "Moderately Embarrassing"
      (if (<= cringe-score cringe-severe)
        "Severely Cringe-worthy"
        "Unbearably Mortifying"
      )
    )
  )
)

;; Update category index
(define-private (add-to-category-index (category (string-ascii 50)) (response-id uint))
  (let
    (
      (current-count (default-to { count: u0 } (map-get? category-count { category: category })))
      (new-count (+ (get count current-count) u1))
    )
    (map-set category-index
      { category: category, index: (get count current-count) }
      { response-id: response-id }
    )
    (map-set category-count
      { category: category }
      { count: new-count }
    )
  )
)

;; Update tag index
(define-private (add-to-tag-index (tag (string-ascii 100)) (response-id uint))
  (let
    (
      (current-count (default-to { count: u0 } (map-get? tag-count { tag: tag })))
      (new-count (+ (get count current-count) u1))
    )
    (map-set tag-index
      { tag: tag, index: (get count current-count) }
      { response-id: response-id }
    )
    (map-set tag-count
      { tag: tag }
      { count: new-count }
    )
  )
)

;; Public Functions

;; Store a behavioral question response
(define-public (store-response
    (question (string-utf8 500))
    (response (string-utf8 1000))
    (category (string-ascii 50))
    (quality-rating uint)
    (interviewer-feedback (string-utf8 300))
    (tags (string-ascii 100))
  )
  (let
    (
      (response-id (var-get total-responses))
      (caller tx-sender)
      (current-time stacks-block-height)
      (cringe-factor (calculate-cringe-factor quality-rating u0))
      (user-data (default-to
        {
          total-responses: u0,
          average-quality: u0,
          total-cringe-score: u0,
          best-response-id: u0,
          worst-response-id: u0,
          three-am-replay-count: u0,
          categories-covered: u0
        }
        (map-get? user-response-stats { user: caller })
      ))
    )
    ;; Validate rating
    (asserts! (and (>= quality-rating min-rating) (<= quality-rating max-rating))
              err-invalid-rating)
    
    ;; Store response
    (map-set response-archive
      { response-id: response-id }
      {
        user: caller,
        question: question,
        response: response,
        category: category,
        quality-rating: quality-rating,
        cringe-factor: cringe-factor,
        timestamp: current-time,
        interviewer-feedback: interviewer-feedback,
        tags: tags,
        replay-count: u0
      }
    )
    
    ;; Update category and tag indices
    (add-to-category-index category response-id)
    (add-to-tag-index tags response-id)
    
    ;; Update counters
    (var-set total-responses (+ response-id u1))
    (var-set total-cringe-score (+ (var-get total-cringe-score) cringe-factor))
    
    ;; Update user stats
    (let
      (
        (new-total (+ (get total-responses user-data) u1))
        (new-avg (/ (+ (* (get average-quality user-data) (get total-responses user-data)) quality-rating) new-total))
      )
      (map-set user-response-stats
        { user: caller }
        {
          total-responses: new-total,
          average-quality: new-avg,
          total-cringe-score: (+ (get total-cringe-score user-data) cringe-factor),
          best-response-id: (if (> quality-rating (default-to u0 (get quality-rating (map-get? response-archive { response-id: (get best-response-id user-data) }))))
                              response-id
                              (get best-response-id user-data)),
          worst-response-id: (if (< quality-rating (default-to u10 (get quality-rating (map-get? response-archive { response-id: (get worst-response-id user-data) }))))
                               response-id
                               (get worst-response-id user-data)),
          three-am-replay-count: (get three-am-replay-count user-data),
          categories-covered: (+ (get categories-covered user-data) u1)
        }
      )
    )
    
    (ok response-id)
  )
)

;; Replay a response (increments replay count and updates cringe factor)
(define-public (replay-response (response-id uint))
  (let
    (
      (response-data (map-get? response-archive { response-id: response-id }))
    )
    (match response-data
      response
      (let
        (
          (new-replay-count (+ (get replay-count response) u1))
          (new-cringe (calculate-cringe-factor (get quality-rating response) new-replay-count))
          (user (get user response))
          (user-stats (default-to
            {
              total-responses: u0,
              average-quality: u0,
              total-cringe-score: u0,
              best-response-id: u0,
              worst-response-id: u0,
              three-am-replay-count: u0,
              categories-covered: u0
            }
            (map-get? user-response-stats { user: user })
          ))
        )
        ;; Update response with new replay count
        (map-set response-archive
          { response-id: response-id }
          (merge response { 
            replay-count: new-replay-count,
            cringe-factor: new-cringe
          })
        )
        
        ;; Update user's 3am replay count
        (map-set user-response-stats
          { user: user }
          (merge user-stats {
            three-am-replay-count: (+ (get three-am-replay-count user-stats) u1)
          })
        )
        
        (ok new-replay-count)
      )
      err-response-not-found
    )
  )
)

;; Update response quality after reflection
(define-public (update-response-quality (response-id uint) (new-rating uint))
  (let
    (
      (response-data (map-get? response-archive { response-id: response-id }))
    )
    (asserts! (and (>= new-rating min-rating) (<= new-rating max-rating))
              err-invalid-rating)
    
    (match response-data
      response
      (begin
        (asserts! (is-eq tx-sender (get user response)) err-not-authorized)
        (map-set response-archive
          { response-id: response-id }
          (merge response {
            quality-rating: new-rating,
            cringe-factor: (calculate-cringe-factor new-rating (get replay-count response))
          })
        )
        (ok true)
      )
      err-response-not-found
    )
  )
)

;; Read-only Functions

;; Get response by ID
(define-read-only (get-response (response-id uint))
  (ok (map-get? response-archive { response-id: response-id }))
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-response-stats { user: user }))
)

;; Get responses by category
(define-read-only (get-response-by-category (category (string-ascii 50)) (index uint))
  (match (map-get? category-index { category: category, index: index })
    entry (ok (map-get? response-archive { response-id: (get response-id entry) }))
    (ok none)
  )
)

;; Get responses by tag
(define-read-only (get-response-by-tag (tag (string-ascii 100)) (index uint))
  (match (map-get? tag-index { tag: tag, index: index })
    entry (ok (map-get? response-archive { response-id: (get response-id entry) }))
    (ok none)
  )
)

;; Get category response count
(define-read-only (get-category-count (category (string-ascii 50)))
  (ok (map-get? category-count { category: category }))
)

;; Get tag usage count
(define-read-only (get-tag-count (tag (string-ascii 100)))
  (ok (map-get? tag-count { tag: tag }))
)

;; Get total responses
(define-read-only (get-total-responses)
  (ok (var-get total-responses))
)

;; Get global cringe score
(define-read-only (get-global-cringe-score)
  (ok (var-get total-cringe-score))
)

;; Get cringe description for a score
(define-read-only (get-cringe-level (cringe-score uint))
  (ok (get-cringe-description cringe-score))
)

;; Check if response is 3am-replay-worthy (cringe factor > moderate threshold)
(define-read-only (is-three-am-worthy (response-id uint))
  (match (map-get? response-archive { response-id: response-id })
    response (ok (> (get cringe-factor response) cringe-moderate))
    err-response-not-found
  )
)

