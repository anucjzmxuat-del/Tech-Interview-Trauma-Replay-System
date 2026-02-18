;; LeetCode Guilt Accumulator Contract
;; Tracks algorithm practice sessions and converts inactive periods into quantifiable shame units

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u100))
(define-constant err-invalid-difficulty (err u101))
(define-constant err-invalid-problem (err u102))
(define-constant err-session-not-found (err u103))
(define-constant err-invalid-goal (err u104))
(define-constant err-no-data (err u105))

;; Difficulty levels
(define-constant difficulty-easy u1)
(define-constant difficulty-medium u2)
(define-constant difficulty-hard u3)

;; Shame calculation constants
(define-constant days-to-shame-multiplier u10)
(define-constant base-shame-unit u5)

;; Data Variables
(define-data-var total-sessions uint u0)
(define-data-var total-problems-solved uint u0)

;; Data Maps

;; Track practice sessions
(define-map practice-sessions
  { session-id: uint }
  {
    user: principal,
    problem-name: (string-ascii 100),
    difficulty: uint,
    timestamp: uint,
    time-spent: uint,
    solved: bool
  }
)

;; Track user statistics
(define-map user-stats
  { user: principal }
  {
    total-sessions: uint,
    problems-solved: uint,
    last-practice-date: uint,
    current-streak: uint,
    longest-streak: uint,
    easy-solved: uint,
    medium-solved: uint,
    hard-solved: uint,
    total-time-spent: uint
  }
)

;; Track user goals
(define-map user-goals
  { user: principal }
  {
    daily-goal: uint,
    weekly-goal: uint,
    current-week-count: uint,
    goal-streak: uint
  }
)

;; Track shame metrics
(define-map shame-tracker
  { user: principal }
  {
    total-shame-units: uint,
    last-shame-calculation: uint,
    days-inactive: uint,
    shame-level: (string-ascii 20)
  }
)

;; Private Functions

;; Calculate days since last practice
(define-private (calculate-days-inactive (last-practice uint) (current-time uint))
  (/ (- current-time last-practice) u144) ;; Assuming ~144 blocks per day
)

;; Calculate shame units based on inactivity
(define-private (calculate-shame-units (days-inactive uint))
  (+ base-shame-unit (* days-inactive days-to-shame-multiplier))
)

;; Determine shame level description
(define-private (get-shame-level-description (shame-units uint))
  (if (<= shame-units u50)
    "Mild Guilt"
    (if (<= shame-units u150)
      "Moderate Shame"
      (if (<= shame-units u300)
        "Severe Regret"
        (if (<= shame-units u500)
          "Existential Crisis"
          "Unemployable Panic"
        )
      )
    )
  )
)

;; Update streak logic
(define-private (update-streak (current-streak uint) (last-practice uint) (current-time uint))
  (let
    (
      (days-since (calculate-days-inactive last-practice current-time))
    )
    (if (<= days-since u1)
      (+ current-streak u1)
      u1 ;; Reset streak if more than 1 day gap
    )
  )
)

;; Public Functions

;; Record a practice session
(define-public (record-practice-session 
    (problem-name (string-ascii 100))
    (difficulty uint)
    (time-spent uint)
    (solved bool)
  )
  (let
    (
      (session-id (var-get total-sessions))
      (caller tx-sender)
      (current-time stacks-block-height)
      (user-data (default-to 
        {
          total-sessions: u0,
          problems-solved: u0,
          last-practice-date: u0,
          current-streak: u0,
          longest-streak: u0,
          easy-solved: u0,
          medium-solved: u0,
          hard-solved: u0,
          total-time-spent: u0
        }
        (map-get? user-stats { user: caller })
      ))
    )
    ;; Validate difficulty
    (asserts! (or (is-eq difficulty difficulty-easy)
                  (or (is-eq difficulty difficulty-medium)
                      (is-eq difficulty difficulty-hard)))
              err-invalid-difficulty)
    
    ;; Store practice session
    (map-set practice-sessions
      { session-id: session-id }
      {
        user: caller,
        problem-name: problem-name,
        difficulty: difficulty,
        timestamp: current-time,
        time-spent: time-spent,
        solved: solved
      }
    )
    
    ;; Update counters
    (var-set total-sessions (+ session-id u1))
    (if solved
      (var-set total-problems-solved (+ (var-get total-problems-solved) u1))
      true
    )
    
    ;; Update user stats
    (let
      (
        (new-streak (update-streak 
          (get current-streak user-data)
          (get last-practice-date user-data)
          current-time
        ))
        (new-problems-solved (if solved (+ (get problems-solved user-data) u1) (get problems-solved user-data)))
      )
      (map-set user-stats
        { user: caller }
        {
          total-sessions: (+ (get total-sessions user-data) u1),
          problems-solved: new-problems-solved,
          last-practice-date: current-time,
          current-streak: new-streak,
          longest-streak: (if (> new-streak (get longest-streak user-data)) new-streak (get longest-streak user-data)),
          easy-solved: (if (and solved (is-eq difficulty difficulty-easy)) 
                          (+ (get easy-solved user-data) u1) 
                          (get easy-solved user-data)),
          medium-solved: (if (and solved (is-eq difficulty difficulty-medium)) 
                            (+ (get medium-solved user-data) u1) 
                            (get medium-solved user-data)),
          hard-solved: (if (and solved (is-eq difficulty difficulty-hard)) 
                          (+ (get hard-solved user-data) u1) 
                          (get hard-solved user-data)),
          total-time-spent: (+ (get total-time-spent user-data) time-spent)
        }
      )
    )
    
    ;; Reset shame tracker on practice
    (map-set shame-tracker
      { user: caller }
      {
        total-shame-units: u0,
        last-shame-calculation: current-time,
        days-inactive: u0,
        shame-level: "None"
      }
    )
    
    (ok session-id)
  )
)

;; Set practice goals
(define-public (set-practice-goals (daily-goal uint) (weekly-goal uint))
  (begin
    (asserts! (and (> daily-goal u0) (> weekly-goal u0)) err-invalid-goal)
    (map-set user-goals
      { user: tx-sender }
      {
        daily-goal: daily-goal,
        weekly-goal: weekly-goal,
        current-week-count: u0,
        goal-streak: u0
      }
    )
    (ok true)
  )
)

;; Calculate and update shame units
(define-public (calculate-current-shame)
  (let
    (
      (caller tx-sender)
      (user-data (map-get? user-stats { user: caller }))
    )
    (match user-data
      stats
      (let
        (
          (days-inactive (calculate-days-inactive 
            (get last-practice-date stats) 
            stacks-block-height
          ))
          (shame-units (calculate-shame-units days-inactive))
          (shame-desc (get-shame-level-description shame-units))
        )
        (map-set shame-tracker
          { user: caller }
          {
            total-shame-units: shame-units,
            last-shame-calculation: stacks-block-height,
            days-inactive: days-inactive,
            shame-level: shame-desc
          }
        )
        (ok shame-units)
      )
      err-no-data
    )
  )
)

;; Read-only Functions

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-stats { user: user }))
)

;; Get practice session details
(define-read-only (get-practice-session (session-id uint))
  (ok (map-get? practice-sessions { session-id: session-id }))
)

;; Get shame metrics
(define-read-only (get-shame-metrics (user principal))
  (ok (map-get? shame-tracker { user: user }))
)

;; Get user goals
(define-read-only (get-user-goals (user principal))
  (ok (map-get? user-goals { user: user }))
)

;; Get total sessions count
(define-read-only (get-total-sessions)
  (ok (var-get total-sessions))
)

;; Get total problems solved globally
(define-read-only (get-total-problems-solved)
  (ok (var-get total-problems-solved))
)

;; Check if user met daily goal
(define-read-only (check-daily-goal-met (user principal))
  (let
    (
      (goals (map-get? user-goals { user: user }))
      (stats (map-get? user-stats { user: user }))
    )
    (match goals
      goal-data
      (match stats
        stat-data
        (ok (>= (get total-sessions stat-data) (get daily-goal goal-data)))
        (ok false)
      )
      (ok false)
    )
  )
)

;; Get current streak
(define-read-only (get-current-streak (user principal))
  (match (map-get? user-stats { user: user })
    stats (ok (get current-streak stats))
    err-no-data
  )
)

;; title: leetcode-guilt-accumulator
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


