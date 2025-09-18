;; Sheltrix Shelter Registry Contract
;; A comprehensive system for managing shelter registrations, capacity tracking,
;; and matching displaced persons with available shelter spaces

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_SHELTER_NOT_FOUND (err u101))
(define-constant ERR_INVALID_CAPACITY (err u102))
(define-constant ERR_SHELTER_FULL (err u103))
(define-constant ERR_INVALID_STATUS (err u104))
(define-constant ERR_ALREADY_REGISTERED (err u105))
(define-constant ERR_INVALID_COORDINATES (err u106))
(define-constant ERR_ASSIGNMENT_NOT_FOUND (err u107))
(define-constant ERR_INVALID_USER (err u108))
(define-constant ERR_INSUFFICIENT_RESOURCES (err u109))

;; Data Variables
(define-data-var next-shelter-id uint u1)
(define-data-var next-assignment-id uint u1)
(define-data-var total-shelters uint u0)
(define-data-var total-capacity uint u0)
(define-data-var total-occupied uint u0)
(define-data-var emergency-mode bool false)

;; Shelter Status Types
(define-data-var shelter-statuses (list 5 (string-ascii 16))
    (list "active" "inactive" "full" "emergency" "maintenance")
)

;; Data Maps
(define-map shelters uint {
    name: (string-ascii 256),
    operator: principal,
    location: (string-ascii 512),
    coordinates: { latitude: int, longitude: int },
    total-capacity: uint,
    current-occupancy: uint,
    available-beds: uint,
    shelter-type: (string-ascii 64),
    amenities: (list 10 (string-ascii 64)),
    status: (string-ascii 16),
    registration-block: uint,
    verified: bool,
    emergency-capacity: uint
})

(define-map shelter-resources uint {
    food-supplies: uint,
    medical-supplies: uint,
    clothing-supplies: uint,
    blankets: uint,
    hygiene-kits: uint,
    water-gallons: uint,
    last-updated: uint
})

(define-map shelter-assignments uint {
    shelter-id: uint,
    user-principal: principal,
    assigned-at: uint,
    check-in-at: (optional uint),
    check-out-at: (optional uint),
    status: (string-ascii 16), ;; "pending", "checked-in", "completed", "cancelled"
    priority-score: uint,
    special-needs: (list 5 (string-ascii 32))
})

(define-map shelter-operators principal {
    organization-name: (string-ascii 256),
    contact-info: (string-ascii 512),
    registration-date: uint,
    verified: bool,
    total-shelters: uint,
    reputation-score: uint
})

(define-map shelter-reviews uint {
    reviewer: principal,
    shelter-id: uint,
    rating: uint, ;; 1-5 scale
    comment: (string-ascii 512),
    review-date: uint,
    verified-stay: bool
})

(define-map emergency-contacts uint {
    shelter-id: uint,
    primary-contact: (string-ascii 256),
    emergency-phone: (string-ascii 32),
    backup-contact: (string-ascii 256),
    local-authorities: (string-ascii 256)
})

;; Read-only functions

(define-read-only (get-shelter (shelter-id uint))
    (map-get? shelters shelter-id)
)

(define-read-only (get-shelter-resources (shelter-id uint))
    (map-get? shelter-resources shelter-id)
)

(define-read-only (get-assignment (assignment-id uint))
    (map-get? shelter-assignments assignment-id)
)

(define-read-only (get-shelter-operator (operator principal))
    (map-get? shelter-operators operator)
)

(define-read-only (get-emergency-contacts (shelter-id uint))
    (map-get? emergency-contacts shelter-id)
)

(define-read-only (get-contract-stats)
    {
        total-shelters: (var-get total-shelters),
        total-capacity: (var-get total-capacity),
        total-occupied: (var-get total-occupied),
        available-capacity: (- (var-get total-capacity) (var-get total-occupied)),
        occupancy-rate: (if (> (var-get total-capacity) u0)
                           (/ (* (var-get total-occupied) u100) (var-get total-capacity))
                           u0),
        emergency-mode: (var-get emergency-mode)
    }
)

(define-read-only (calculate-priority-score (user-principal principal))
    ;; Basic priority calculation - can be enhanced with external data
    ;; For now, returns a default priority score
    u50
)

(define-read-only (find-available-shelters (max-distance uint))
    ;; Returns list of shelter IDs with available capacity
    ;; This is a simplified implementation
    (list (var-get next-shelter-id))
)

(define-read-only (get-shelter-by-location (target-lat int) (target-lon int) (max-distance uint))
    ;; Find shelters within specified distance
    ;; Simplified implementation returns first available shelter
    (if (> (var-get total-shelters) u0)
        (some u1)
        none
    )
)

;; Public functions

;; Register a new shelter operator
(define-public (register-operator (org-name (string-ascii 256)) (contact-info (string-ascii 512)))
    (let
        (
            (existing-operator (map-get? shelter-operators tx-sender))
        )
        (asserts! (is-none existing-operator) ERR_ALREADY_REGISTERED)
        (map-set shelter-operators tx-sender {
            organization-name: org-name,
            contact-info: contact-info,
            registration-date: u0,
            verified: false,
            total-shelters: u0,
            reputation-score: u100
        })
        (ok true)
    )
)

;; Register a new shelter
(define-public (register-shelter 
    (name (string-ascii 256))
    (location (string-ascii 512))
    (latitude int)
    (longitude int)
    (capacity uint)
    (shelter-type (string-ascii 64))
    (amenities (list 10 (string-ascii 64)))
    (emergency-capacity uint)
)
    (let
        (
            (shelter-id (var-get next-shelter-id))
            (operator-info (unwrap! (map-get? shelter-operators tx-sender) ERR_UNAUTHORIZED))
        )
        (asserts! (> capacity u0) ERR_INVALID_CAPACITY)
        (asserts! (and (>= latitude -90000000) (<= latitude 90000000)) ERR_INVALID_COORDINATES)
        (asserts! (and (>= longitude -180000000) (<= longitude 180000000)) ERR_INVALID_COORDINATES)
        
        ;; Register the shelter
        (map-set shelters shelter-id {
            name: name,
            operator: tx-sender,
            location: location,
            coordinates: { latitude: latitude, longitude: longitude },
            total-capacity: capacity,
            current-occupancy: u0,
            available-beds: capacity,
            shelter-type: shelter-type,
            amenities: amenities,
            status: "active",
            registration-block: u0,
            verified: false,
            emergency-capacity: emergency-capacity
        })
        
        ;; Initialize resources
        (map-set shelter-resources shelter-id {
            food-supplies: u0,
            medical-supplies: u0,
            clothing-supplies: u0,
            blankets: u0,
            hygiene-kits: u0,
            water-gallons: u0,
            last-updated: u0
        })
        
        ;; Update operator stats
        (map-set shelter-operators tx-sender
            (merge operator-info { 
                total-shelters: (+ (get total-shelters operator-info) u1)
            })
        )
        
        ;; Update global stats
        (var-set next-shelter-id (+ shelter-id u1))
        (var-set total-shelters (+ (var-get total-shelters) u1))
        (var-set total-capacity (+ (var-get total-capacity) capacity))
        
        (ok shelter-id)
    )
)

;; Update shelter capacity and status
(define-public (update-shelter-status (shelter-id uint) (new-status (string-ascii 16)) (occupancy-change int))
    (let
        (
            (shelter (unwrap! (map-get? shelters shelter-id) ERR_SHELTER_NOT_FOUND))
            (new-occupancy (if (>= occupancy-change 0)
                             (+ (get current-occupancy shelter) (to-uint occupancy-change))
                             (if (>= (get current-occupancy shelter) (to-uint (- 0 occupancy-change)))
                                 (- (get current-occupancy shelter) (to-uint (- 0 occupancy-change)))
                                 u0
                             )
                         ))
        )
        (asserts! (is-eq tx-sender (get operator shelter)) ERR_UNAUTHORIZED)
        (asserts! (<= new-occupancy (get total-capacity shelter)) ERR_INVALID_CAPACITY)
        
        ;; Update shelter
        (map-set shelters shelter-id
            (merge shelter {
                current-occupancy: new-occupancy,
                available-beds: (- (get total-capacity shelter) new-occupancy),
                status: new-status
            })
        )
        
        ;; Update global occupancy
        (var-set total-occupied 
            (if (>= occupancy-change 0)
                (+ (var-get total-occupied) (to-uint occupancy-change))
                (if (>= (var-get total-occupied) (to-uint (- 0 occupancy-change)))
                    (- (var-get total-occupied) (to-uint (- 0 occupancy-change)))
                    u0
                )
            )
        )
        
        (ok true)
    )
)

;; Assign a user to a shelter
(define-public (assign-to-shelter (shelter-id uint) (user-principal principal) (special-needs (list 5 (string-ascii 32))))
    (let
        (
            (shelter (unwrap! (map-get? shelters shelter-id) ERR_SHELTER_NOT_FOUND))
            (assignment-id (var-get next-assignment-id))
            (priority (calculate-priority-score user-principal))
        )
        (asserts! (> (get available-beds shelter) u0) ERR_SHELTER_FULL)
        (asserts! (is-eq (get status shelter) "active") ERR_INVALID_STATUS)
        
        ;; Create assignment
        (map-set shelter-assignments assignment-id {
            shelter-id: shelter-id,
            user-principal: user-principal,
            assigned-at: u0,
            check-in-at: none,
            check-out-at: none,
            status: "pending",
            priority-score: priority,
            special-needs: special-needs
        })
        
        ;; Update shelter occupancy
        (try! (update-shelter-status shelter-id (get status shelter) 1))
        
        (var-set next-assignment-id (+ assignment-id u1))
        (ok assignment-id)
    )
)

;; Check in a user to their assigned shelter
(define-public (check-in (assignment-id uint))
    (let
        (
            (assignment (unwrap! (map-get? shelter-assignments assignment-id) ERR_ASSIGNMENT_NOT_FOUND))
        )
        (asserts! (is-eq tx-sender (get user-principal assignment)) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get status assignment) "pending") ERR_INVALID_STATUS)
        
        (map-set shelter-assignments assignment-id
            (merge assignment {
                status: "checked-in",
                check-in-at: (some u0)
            })
        )
        (ok true)
    )
)

;; Check out a user from shelter
(define-public (check-out (assignment-id uint))
    (let
        (
            (assignment (unwrap! (map-get? shelter-assignments assignment-id) ERR_ASSIGNMENT_NOT_FOUND))
        )
        (asserts! (is-eq tx-sender (get user-principal assignment)) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get status assignment) "checked-in") ERR_INVALID_STATUS)
        
        ;; Update assignment
        (map-set shelter-assignments assignment-id
            (merge assignment {
                status: "completed",
                check-out-at: (some u0)
            })
        )
        
        ;; Update shelter occupancy
        (try! (update-shelter-status (get shelter-id assignment) "active" -1))
        
        (ok true)
    )
)

;; Update shelter resources
(define-public (update-resources 
    (shelter-id uint)
    (food uint) 
    (medical uint)
    (clothing uint)
    (blankets uint)
    (hygiene uint)
    (water uint)
)
    (let
        (
            (shelter (unwrap! (map-get? shelters shelter-id) ERR_SHELTER_NOT_FOUND))
        )
        (asserts! (is-eq tx-sender (get operator shelter)) ERR_UNAUTHORIZED)
        
        (map-set shelter-resources shelter-id {
            food-supplies: food,
            medical-supplies: medical,
            clothing-supplies: clothing,
            blankets: blankets,
            hygiene-kits: hygiene,
            water-gallons: water,
            last-updated: u0
        })
        (ok true)
    )
)

;; Emergency shelter activation
(define-public (activate-emergency-mode)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set emergency-mode true)
        (ok true)
    )
)

(define-public (deactivate-emergency-mode)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set emergency-mode false)
        (ok true)
    )
)

;; Verify shelter
(define-public (verify-shelter (shelter-id uint))
    (let
        (
            (shelter (unwrap! (map-get? shelters shelter-id) ERR_SHELTER_NOT_FOUND))
        )
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        
        (map-set shelters shelter-id
            (merge shelter { verified: true })
        )
        (ok true)
    )
)

