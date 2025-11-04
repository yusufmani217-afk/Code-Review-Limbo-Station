;; suggestion-spiral-staircase
;; Turns one nit into a twelve-comment odyssey.
;;
;; This contract captures the recursive nature of code review suggestions,
;; where a single comment spawns nested threads of discussion, counter-suggestions,
;; and philosophical debates about naming conventions.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-invalid-input (err u204))
(define-constant err-already-resolved (err u205))
(define-constant err-max-depth-reached (err u206))
(define-constant err-thread-closed (err u207))

;; Thread States
(define-constant thread-state-open u0)
(define-constant thread-state-active u1)
(define-constant thread-state-escalated u2)
(define-constant thread-state-resolved u3)
(define-constant thread-state-abandoned u4)

;; Maximum nesting depth (prevent infinite spirals)
(define-constant max-thread-depth u20)

;; Data Variables
(define-data-var suggestion-counter uint u0)
(define-data-var total-threads uint u0)
(define-data-var total-escalations uint u0)
(define-data-var deepest-thread-depth uint u0)

;; Data Maps
(define-map suggestions
  { suggestion-id: uint }
  {
    author: principal,
    pr-id: uint,
    content: (string-ascii 512),
    thread-depth: uint,
    reply-count: uint,
    parent-id: (optional uint),
    state: uint,
    is-escalated: bool,
    created-at: uint,
    resolved-at: (optional uint)
  }
)

(define-map suggestion-threads
  { thread-id: uint }
  {
    root-suggestion-id: uint,
    total-comments: uint,
    unique-participants: uint,
    current-depth: uint,
    escalation-count: uint,
    is-philosophical: bool,
    created-at: uint,
    last-activity-at: uint
  }
)

(define-map thread-participants
  { thread-id: uint, participant: principal }
  {
    comment-count: uint,
    first-commented-at: uint,
    last-commented-at: uint
  }
)

(define-map user-statistics
  { user: principal }
  {
    total-suggestions: uint,
    total-replies: uint,
    total-escalations-caused: uint,
    deepest-thread-created: uint,
    threads-resolved: uint
  }
)

(define-map pr-suggestion-summary
  { pr-id: uint }
  {
    total-suggestions: uint,
    active-threads: uint,
    resolved-threads: uint,
    total-escalations: uint
  }
)

;; Private Functions
(define-private (is-suggestion-author (suggestion-id uint) (caller principal))
  (match (map-get? suggestions { suggestion-id: suggestion-id })
    suggestion (is-eq (get author suggestion) caller)
    false
  )
)

(define-private (update-thread-depth (thread-id uint) (new-depth uint))
  (match (map-get? suggestion-threads { thread-id: thread-id })
    thread
    (begin
      (map-set suggestion-threads
        { thread-id: thread-id }
        (merge thread { 
          current-depth: new-depth,
          last-activity-at: stacks-block-height
        })
      )
      (if (> new-depth (var-get deepest-thread-depth))
        (var-set deepest-thread-depth new-depth)
        true
      )
      (ok true)
    )
    err-not-found
  )
)

(define-private (increment-participant-count (thread-id uint) (participant principal))
  (begin
    (match (map-get? thread-participants { thread-id: thread-id, participant: participant })
      existing
      (map-set thread-participants
        { thread-id: thread-id, participant: participant }
        (merge existing {
          comment-count: (+ (get comment-count existing) u1),
          last-commented-at: stacks-block-height
        })
      )
      (begin
        (map-set thread-participants
          { thread-id: thread-id, participant: participant }
          {
            comment-count: u1,
            first-commented-at: stacks-block-height,
            last-commented-at: stacks-block-height
          }
        )
        (match (map-get? suggestion-threads { thread-id: thread-id })
          thread (map-set suggestion-threads
            { thread-id: thread-id }
            (merge thread {
              unique-participants: (+ (get unique-participants thread) u1)
            })
          )
          false
        )
      )
    )
    (ok true)
  )
)

;; Public Functions
(define-public (create-suggestion (pr-id uint) (content (string-ascii 512)))
  (let
    (
      (suggestion-id (+ (var-get suggestion-counter) u1))
      (author tx-sender)
      (thread-id suggestion-id)
    )
    (asserts! (> (len content) u0) err-invalid-input)
    
    (map-set suggestions
      { suggestion-id: suggestion-id }
      {
        author: author,
        pr-id: pr-id,
        content: content,
        thread-depth: u0,
        reply-count: u0,
        parent-id: none,
        state: thread-state-open,
        is-escalated: false,
        created-at: stacks-block-height,
        resolved-at: none
      }
    )
    
    (map-set suggestion-threads
      { thread-id: thread-id }
      {
        root-suggestion-id: suggestion-id,
        total-comments: u1,
        unique-participants: u1,
        current-depth: u0,
        escalation-count: u0,
        is-philosophical: false,
        created-at: stacks-block-height,
        last-activity-at: stacks-block-height
      }
    )
    
    (unwrap-panic (increment-participant-count thread-id author))
    
    (match (map-get? user-statistics { user: author })
      stats (map-set user-statistics
        { user: author }
        (merge stats { total-suggestions: (+ (get total-suggestions stats) u1) })
      )
      (map-set user-statistics
        { user: author }
        {
          total-suggestions: u1,
          total-replies: u0,
          total-escalations-caused: u0,
          deepest-thread-created: u0,
          threads-resolved: u0
        }
      )
    )
    
    (match (map-get? pr-suggestion-summary { pr-id: pr-id })
      summary (map-set pr-suggestion-summary
        { pr-id: pr-id }
        (merge summary {
          total-suggestions: (+ (get total-suggestions summary) u1),
          active-threads: (+ (get active-threads summary) u1)
        })
      )
      (map-set pr-suggestion-summary
        { pr-id: pr-id }
        { total-suggestions: u1, active-threads: u1, resolved-threads: u0, total-escalations: u0 }
      )
    )
    
    (var-set suggestion-counter suggestion-id)
    (var-set total-threads (+ (var-get total-threads) u1))
    (ok suggestion-id)
  )
)

(define-public (reply-to-suggestion (parent-id uint) (content (string-ascii 512)))
  (let
    (
      (parent (unwrap! (map-get? suggestions { suggestion-id: parent-id }) err-not-found))
      (suggestion-id (+ (var-get suggestion-counter) u1))
      (author tx-sender)
      (new-depth (+ (get thread-depth parent) u1))
      (thread-id (default-to parent-id (get parent-id parent)))
    )
    (asserts! (> (len content) u0) err-invalid-input)
    (asserts! (< new-depth max-thread-depth) err-max-depth-reached)
    (asserts! (not (is-eq (get state parent) thread-state-resolved)) err-thread-closed)
    
    (map-set suggestions
      { suggestion-id: suggestion-id }
      {
        author: author,
        pr-id: (get pr-id parent),
        content: content,
        thread-depth: new-depth,
        reply-count: u0,
        parent-id: (some parent-id),
        state: thread-state-active,
        is-escalated: false,
        created-at: stacks-block-height,
        resolved-at: none
      }
    )
    
    (map-set suggestions
      { suggestion-id: parent-id }
      (merge parent {
        reply-count: (+ (get reply-count parent) u1),
        state: thread-state-active
      })
    )
    
    (match (map-get? suggestion-threads { thread-id: thread-id })
      thread (map-set suggestion-threads
        { thread-id: thread-id }
        (merge thread {
          total-comments: (+ (get total-comments thread) u1),
          last-activity-at: stacks-block-height
        })
      )
      false
    )
    
    (unwrap-panic (update-thread-depth thread-id new-depth))
    (unwrap-panic (increment-participant-count thread-id author))
    
    (match (map-get? user-statistics { user: author })
      stats (map-set user-statistics
        { user: author }
        (merge stats {
          total-replies: (+ (get total-replies stats) u1),
          deepest-thread-created: (if (> new-depth (get deepest-thread-created stats)) 
                                     new-depth 
                                     (get deepest-thread-created stats))
        })
      )
      (map-set user-statistics
        { user: author }
        {
          total-suggestions: u0,
          total-replies: u1,
          total-escalations-caused: u0,
          deepest-thread-created: new-depth,
          threads-resolved: u0
        }
      )
    )
    
    (var-set suggestion-counter suggestion-id)
    (ok suggestion-id)
  )
)

(define-public (escalate-thread (suggestion-id uint))
  (let
    (
      (suggestion (unwrap! (map-get? suggestions { suggestion-id: suggestion-id }) err-not-found))
      (thread-id (default-to suggestion-id (get parent-id suggestion)))
      (author tx-sender)
    )
    (asserts! (not (get is-escalated suggestion)) err-already-exists)
    
    (map-set suggestions
      { suggestion-id: suggestion-id }
      (merge suggestion {
        is-escalated: true,
        state: thread-state-escalated
      })
    )
    
    (match (map-get? suggestion-threads { thread-id: thread-id })
      thread (begin
        (map-set suggestion-threads
          { thread-id: thread-id }
          (merge thread {
            escalation-count: (+ (get escalation-count thread) u1),
            is-philosophical: (>= (+ (get escalation-count thread) u1) u3)
          })
        )
        
        (match (map-get? pr-suggestion-summary { pr-id: (get pr-id suggestion) })
          summary (map-set pr-suggestion-summary
            { pr-id: (get pr-id suggestion) }
            (merge summary {
              total-escalations: (+ (get total-escalations summary) u1)
            })
          )
          false
        )
      )
      false
    )
    
    (match (map-get? user-statistics { user: author })
      stats (map-set user-statistics
        { user: author }
        (merge stats {
          total-escalations-caused: (+ (get total-escalations-caused stats) u1)
        })
      )
      false
    )
    
    (var-set total-escalations (+ (var-get total-escalations) u1))
    (ok true)
  )
)

(define-public (resolve-suggestion (suggestion-id uint))
  (let
    (
      (suggestion (unwrap! (map-get? suggestions { suggestion-id: suggestion-id }) err-not-found))
      (author tx-sender)
    )
    (asserts! (is-suggestion-author suggestion-id author) err-unauthorized)
    (asserts! (not (is-eq (get state suggestion) thread-state-resolved)) err-already-resolved)
    
    (map-set suggestions
      { suggestion-id: suggestion-id }
      (merge suggestion {
        state: thread-state-resolved,
        resolved-at: (some stacks-block-height)
      })
    )
    
    (match (map-get? pr-suggestion-summary { pr-id: (get pr-id suggestion) })
      summary (map-set pr-suggestion-summary
        { pr-id: (get pr-id suggestion) }
        (merge summary {
          active-threads: (if (> (get active-threads summary) u0) 
                            (- (get active-threads summary) u1) 
                            u0),
          resolved-threads: (+ (get resolved-threads summary) u1)
        })
      )
      false
    )
    
    (match (map-get? user-statistics { user: author })
      stats (map-set user-statistics
        { user: author }
        (merge stats {
          threads-resolved: (+ (get threads-resolved stats) u1)
        })
      )
      false
    )
    
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-suggestion (suggestion-id uint))
  (ok (map-get? suggestions { suggestion-id: suggestion-id }))
)

(define-read-only (get-thread-info (thread-id uint))
  (ok (map-get? suggestion-threads { thread-id: thread-id }))
)

(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-statistics { user: user }))
)

(define-read-only (get-pr-summary (pr-id uint))
  (ok (map-get? pr-suggestion-summary { pr-id: pr-id }))
)

(define-read-only (get-total-suggestions)
  (ok (var-get suggestion-counter))
)

(define-read-only (get-total-escalations)
  (ok (var-get total-escalations))
)

(define-read-only (get-deepest-thread)
  (ok (var-get deepest-thread-depth))
)

(define-read-only (get-participant-info (thread-id uint) (participant principal))
  (ok (map-get? thread-participants { thread-id: thread-id, participant: participant }))
)

;; title: suggestion-spiral-staircase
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

