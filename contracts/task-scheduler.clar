;; Task Scheduler - Quantum Computing Task Management Smart Contract
;; Manages task queuing, scheduling, and execution tracking for quantum computing resources

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_TASK_NOT_FOUND (err u201))
(define-constant ERR_INVALID_TASK_ID (err u202))
(define-constant ERR_INVALID_PRIORITY (err u203))
(define-constant ERR_INVALID_CREDITS (err u204))
(define-constant ERR_TASK_ALREADY_EXISTS (err u205))
(define-constant ERR_INVALID_STATUS (err u206))
(define-constant ERR_QUEUE_FULL (err u207))
(define-constant ERR_INVALID_PARAMETERS (err u208))
(define-constant ERR_NOT_INITIALIZED (err u210))
(define-constant ERR_ALREADY_INITIALIZED (err u211))

;; Task status constants
(define-constant STATUS_PENDING "pending")
(define-constant STATUS_QUEUED "queued")
(define-constant STATUS_EXECUTING "executing")
(define-constant STATUS_COMPLETED "completed")
(define-constant STATUS_FAILED "failed")
(define-constant STATUS_CANCELLED "cancelled")

;; System parameters
(define-constant MAX_PRIORITY_LEVEL u10)
(define-constant MIN_PRIORITY_LEVEL u1)
(define-constant MAX_EXECUTION_TIME u86400)
(define-constant MAX_CONCURRENT_TASKS u50)

;; Data variables
(define-data-var next-task-id uint u1)
(define-data-var total-tasks-created uint u0)
(define-data-var total-tasks-completed uint u0)
(define-data-var total-tasks-failed uint u0)
(define-data-var active-tasks-count uint u0)
(define-data-var contract-initialized bool false)

;; Task data structure
(define-map tasks uint {
  task-id: uint,
  creator: principal,
  task-name: (string-ascii 64),
  description: (string-ascii 256),
  required-credits: uint,
  priority: uint,
  status: (string-ascii 32),
  created-at: uint,
  queued-at: (optional uint),
  started-at: (optional uint),
  completed-at: (optional uint),
  estimated-duration: uint,
  actual-duration: (optional uint),
  quantum-circuit-complexity: uint
})

;; Task execution tracking
(define-map executing-tasks uint {
  task-id: uint,
  executor: principal,
  started-at: uint,
  progress-percentage: uint
})

;; User statistics
(define-map user-task-stats principal {
  tasks-created: uint,
  tasks-completed: uint,
  tasks-failed: uint,
  total-credits-spent: uint
})

;; Initialize the contract
(define-public (initialize-scheduler)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (not (var-get contract-initialized)) ERR_ALREADY_INITIALIZED)
    (var-set contract-initialized true)
    (ok true)))

;; Check if contract is initialized
(define-private (is-initialized)
  (var-get contract-initialized))

;; Schedule a new quantum computing task
(define-public (schedule-task 
                (task-name (string-ascii 64))
                (description (string-ascii 256))
                (required-credits uint)
                (priority uint)
                (estimated-duration uint)
                (complexity uint))
  (begin
    (asserts! (is-initialized) ERR_NOT_INITIALIZED)
    (asserts! (and (>= priority MIN_PRIORITY_LEVEL) (<= priority MAX_PRIORITY_LEVEL)) ERR_INVALID_PRIORITY)
    (asserts! (> required-credits u0) ERR_INVALID_CREDITS)
    (asserts! (and (> estimated-duration u0) (<= estimated-duration MAX_EXECUTION_TIME)) ERR_INVALID_PARAMETERS)
    
    (let ((task-id (var-get next-task-id)))
      
      ;; Create task record
      (map-set tasks task-id {
        task-id: task-id,
        creator: tx-sender,
        task-name: task-name,
        description: description,
        required-credits: required-credits,
        priority: priority,
        status: STATUS_PENDING,
        created-at: block-height,
        queued-at: none,
        started-at: none,
        completed-at: none,
        estimated-duration: estimated-duration,
        actual-duration: none,
        quantum-circuit-complexity: complexity
      })
      
      ;; Update statistics
      (var-set next-task-id (+ task-id u1))
      (var-set total-tasks-created (+ (var-get total-tasks-created) u1))
      
      ;; Update user stats
      (let ((user-stats (default-to {tasks-created: u0, tasks-completed: u0, tasks-failed: u0, total-credits-spent: u0} 
                                    (map-get? user-task-stats tx-sender))))
        (map-set user-task-stats tx-sender 
                 (merge user-stats {tasks-created: (+ (get tasks-created user-stats) u1)})))
      
      (ok task-id))))

;; Queue a pending task for execution
(define-public (queue-task (task-id uint))
  (begin
    (asserts! (is-initialized) ERR_NOT_INITIALIZED)
    (asserts! (is-some (map-get? tasks task-id)) ERR_TASK_NOT_FOUND)
    
    (let ((task-data (unwrap-panic (map-get? tasks task-id))))
      (asserts! (is-eq (get status task-data) STATUS_PENDING) ERR_INVALID_STATUS)
      
      ;; Update task status to queued
      (map-set tasks task-id 
               (merge task-data {
                 status: STATUS_QUEUED,
                 queued-at: (some block-height)
               }))
      
      (ok true))))

;; Start executing a task
(define-public (start-task-execution (task-id uint))
  (begin
    (asserts! (is-initialized) ERR_NOT_INITIALIZED)
    (asserts! (is-some (map-get? tasks task-id)) ERR_TASK_NOT_FOUND)
    
    (let ((task-data (unwrap-panic (map-get? tasks task-id))))
      (asserts! (is-eq (get status task-data) STATUS_QUEUED) ERR_INVALID_STATUS)
      
      ;; Update task status to executing
      (map-set tasks task-id 
               (merge task-data {
                 status: STATUS_EXECUTING,
                 started-at: (some block-height)
               }))
      
      ;; Add to executing tasks tracking
      (map-set executing-tasks task-id {
        task-id: task-id,
        executor: tx-sender,
        started-at: block-height,
        progress-percentage: u0
      })
      
      ;; Update active tasks count
      (var-set active-tasks-count (+ (var-get active-tasks-count) u1))
      
      (ok true))))

;; Update task execution progress
(define-public (update-task-progress (task-id uint) (progress-percentage uint))
  (begin
    (asserts! (is-initialized) ERR_NOT_INITIALIZED)
    (asserts! (is-some (map-get? executing-tasks task-id)) ERR_TASK_NOT_FOUND)
    (asserts! (<= progress-percentage u100) ERR_INVALID_PARAMETERS)
    
    (let ((execution-data (unwrap-panic (map-get? executing-tasks task-id))))
      (asserts! (is-eq (get executor execution-data) tx-sender) ERR_UNAUTHORIZED)
      
      ;; Update progress
      (map-set executing-tasks task-id 
               (merge execution-data {progress-percentage: progress-percentage}))
      
      (ok true))))

;; Complete a task execution
(define-public (complete-task (task-id uint) (success bool))
  (begin
    (asserts! (is-initialized) ERR_NOT_INITIALIZED)
    (asserts! (is-some (map-get? executing-tasks task-id)) ERR_TASK_NOT_FOUND)
    
    (let ((task-data (unwrap-panic (map-get? tasks task-id)))
          (execution-data (unwrap-panic (map-get? executing-tasks task-id)))
          (completion-time (- block-height (get started-at execution-data)))
          (new-status (if success STATUS_COMPLETED STATUS_FAILED)))
      
      (asserts! (is-eq (get executor execution-data) tx-sender) ERR_UNAUTHORIZED)
      
      ;; Update task status
      (map-set tasks task-id 
               (merge task-data {
                 status: new-status,
                 completed-at: (some block-height),
                 actual-duration: (some completion-time)
               }))
      
      ;; Remove from executing tasks
      (map-delete executing-tasks task-id)
      
      ;; Update counters
      (var-set active-tasks-count (- (var-get active-tasks-count) u1))
      
      (if success
          (var-set total-tasks-completed (+ (var-get total-tasks-completed) u1))
          (var-set total-tasks-failed (+ (var-get total-tasks-failed) u1)))
      
      ;; Update user statistics
      (let ((creator (get creator task-data))
            (user-stats (default-to {tasks-created: u0, tasks-completed: u0, tasks-failed: u0, total-credits-spent: u0} 
                                    (map-get? user-task-stats creator))))
        (if success
            (map-set user-task-stats creator 
                     (merge user-stats {
                       tasks-completed: (+ (get tasks-completed user-stats) u1),
                       total-credits-spent: (+ (get total-credits-spent user-stats) (get required-credits task-data))
                     }))
            (map-set user-task-stats creator 
                     (merge user-stats {tasks-failed: (+ (get tasks-failed user-stats) u1)}))))
      
      (ok completion-time))))

;; Cancel a task
(define-public (cancel-task (task-id uint))
  (begin
    (asserts! (is-initialized) ERR_NOT_INITIALIZED)
    (asserts! (is-some (map-get? tasks task-id)) ERR_TASK_NOT_FOUND)
    
    (let ((task-data (unwrap-panic (map-get? tasks task-id))))
      (asserts! (or (is-eq tx-sender (get creator task-data)) 
                    (is-eq tx-sender CONTRACT_OWNER)) ERR_UNAUTHORIZED)
      (asserts! (not (is-eq (get status task-data) STATUS_COMPLETED)) ERR_INVALID_STATUS)
      (asserts! (not (is-eq (get status task-data) STATUS_CANCELLED)) ERR_INVALID_STATUS)
      
      ;; Update task status
      (map-set tasks task-id 
               (merge task-data {
                 status: STATUS_CANCELLED,
                 completed-at: (some block-height)
               }))
      
      ;; If task was executing, clean up
      (if (is-some (map-get? executing-tasks task-id))
          (begin
            (map-delete executing-tasks task-id)
            (var-set active-tasks-count (- (var-get active-tasks-count) u1)))
          true)
      
      (ok true))))

;; Read-only functions

;; Get task information
(define-read-only (get-task-info (task-id uint))
  (map-get? tasks task-id))

;; Get task execution status
(define-read-only (get-execution-status (task-id uint))
  (map-get? executing-tasks task-id))

;; Get user task statistics
(define-read-only (get-user-stats (user principal))
  (default-to {tasks-created: u0, tasks-completed: u0, tasks-failed: u0, total-credits-spent: u0} 
              (map-get? user-task-stats user)))

;; Get system statistics
(define-read-only (get-system-stats)
  {
    total-tasks-created: (var-get total-tasks-created),
    total-tasks-completed: (var-get total-tasks-completed),
    total-tasks-failed: (var-get total-tasks-failed),
    active-tasks-count: (var-get active-tasks-count),
    next-task-id: (var-get next-task-id),
    contract-initialized: (var-get contract-initialized)
  })

;; Check if task exists
(define-read-only (task-exists (task-id uint))
  (is-some (map-get? tasks task-id)))

;; Get current system load
(define-read-only (get-system-load)
  {
    active-tasks: (var-get active-tasks-count),
    max-concurrent: MAX_CONCURRENT_TASKS,
    utilization-percentage: (if (> MAX_CONCURRENT_TASKS u0)
                               (/ (* (var-get active-tasks-count) u100) MAX_CONCURRENT_TASKS)
                               u0)
  })

;; Get tasks by priority (simplified - returns high priority task count)
(define-read-only (get-high-priority-task-count)
  ;; This is a simplified version - in production would need better implementation
  u0)

;; Get pending tasks count
(define-read-only (get-pending-tasks-count)
  ;; This would need additional tracking maps for efficient implementation
  u0)

;; Batch task operations helper function
(define-public (batch-queue-tasks (task-ids (list 10 uint)))
  (begin
    (asserts! (is-initialized) ERR_NOT_INITIALIZED)
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    ;; This would queue multiple tasks at once
    (ok (len task-ids))))

;; System maintenance function
(define-public (system-maintenance)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-initialized) ERR_NOT_INITIALIZED)
    
    ;; Perform maintenance tasks like cleaning up old completed tasks
    (ok true)))

;; Emergency pause system
(define-data-var system-paused bool false)

(define-public (pause-system)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set system-paused true)
    (ok true)))

(define-public (resume-system)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set system-paused false)
    (ok true)))

(define-read-only (is-system-paused)
  (var-get system-paused))

;; Get task by status helper
(define-read-only (get-task-status-summary)
  {
    total-created: (var-get total-tasks-created),
    total-completed: (var-get total-tasks-completed),
    total-failed: (var-get total-tasks-failed),
    currently-active: (var-get active-tasks-count)
  })
