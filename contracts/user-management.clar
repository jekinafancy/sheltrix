;; Sheltrix User Management Contract
;; A comprehensive system for managing displaced person profiles, needs assessment,
;; and privacy-preserving identity management for shelter assignments

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_USER_NOT_FOUND (err u201))
(define-constant ERR_ALREADY_REGISTERED (err u202))
(define-constant ERR_INVALID_STATUS (err u203))
(define-constant ERR_INVALID_PRIORITY (err u204))
(define-constant ERR_PROFILE_LOCKED (err u205))
(define-constant ERR_INVALID_AGE (err u206))
(define-constant ERR_MISSING_EMERGENCY_CONTACT (err u207))
(define-constant ERR_INVALID_VERIFICATION (err u208))
(define-constant ERR_REQUEST_NOT_FOUND (err u209))

;; Data Variables
(define-data-var total-users uint u0)
(define-data-var total-active-users uint u0)
(define-data-var total-shelter-requests uint u0)
(define-data-var next-request-id uint u1)
(define-data-var emergency-alert-active bool false)

;; User Status Types
(define-data-var user-statuses (list 6 (string-ascii 16))
    (list "active" "inactive" "assigned" "sheltered" "relocated" "archived")
)

;; Priority Levels
(define-data-var priority-levels (list 5 (string-ascii 16))
    (list "emergency" "high" "medium" "low" "routine")
)

;; Data Maps
(define-map user-profiles principal {
    full-name: (string-ascii 256),
    age: uint,
    gender: (string-ascii 16),
    family-size: uint,
    has-children: bool,
    has-elderly: bool,
    has-disabilities: bool,
    medical-conditions: (list 5 (string-ascii 64)),
    languages-spoken: (list 3 (string-ascii 32)),
    registration-date: uint,
    last-updated: uint,
    profile-status: (string-ascii 16),
    privacy-level: uint, ;; 1-5 scale, 5 being most private
    verified: bool,
    priority-score: uint
})

(define-map user-locations principal {
    current-location: (string-ascii 512),
    coordinates: { latitude: int, longitude: int },
    preferred-region: (string-ascii 256),
    mobility-restrictions: bool,
    transportation-needed: bool,
    max-travel-distance: uint,
    location-updated: uint
})

(define-map emergency-contacts principal {
    primary-name: (string-ascii 256),
    primary-phone: (string-ascii 32),
    primary-relationship: (string-ascii 64),
    secondary-name: (optional (string-ascii 256)),
    secondary-phone: (optional (string-ascii 32)),
    secondary-relationship: (optional (string-ascii 64)),
    local-authority-contact: (optional (string-ascii 256))
})

(define-map shelter-requests uint {
    user-principal: principal,
    request-type: (string-ascii 32), ;; "immediate", "planned", "emergency"
    urgency-level: (string-ascii 16),
    special-requirements: (list 5 (string-ascii 64)),
    preferred-shelter-type: (string-ascii 64),
    accommodation-needs: (list 3 (string-ascii 64)),
    requested-at: uint,
    status: (string-ascii 16), ;; "pending", "processing", "matched", "fulfilled", "cancelled"
    assigned-shelter-id: (optional uint),
    notes: (optional (string-ascii 512))
})

(define-map user-assignments principal {
    current-assignment-id: (optional uint),
    assignment-history: (list 10 uint),
    total-assignments: uint,
    current-shelter-id: (optional uint),
    assignment-status: (string-ascii 16),
    last-assignment-date: (optional uint)
})

(define-map need-assessments principal {
    housing-urgency: uint, ;; 1-10 scale
    financial-resources: uint, ;; 1-5 scale
    support-network: uint, ;; 1-5 scale
    health-status: uint, ;; 1-5 scale
    safety-concerns: (list 3 (string-ascii 64)),
    additional-vulnerabilities: (list 5 (string-ascii 64)),
    assessment-date: uint,
    assessed-by: (optional principal),
    review-required: bool
})

(define-map user-documents principal {
    has-id-document: bool,
    has-medical-records: bool,
    has-proof-of-displacement: bool,
    document-verification-level: uint, ;; 0-3 scale
    verification-date: (optional uint),
    verified-by: (optional principal)
})

;; Privacy and consent tracking
(define-map user-consent principal {
    data-sharing-consent: bool,
    location-sharing-consent: bool,
    emergency-contact-consent: bool,
    medical-info-sharing: bool,
    photo-consent: bool,
    consent-date: uint,
    consent-updated: uint
})

;; Read-only functions

(define-read-only (get-user-profile (user principal))
    (map-get? user-profiles user)
)

(define-read-only (get-user-location (user principal))
    (map-get? user-locations user)
)

(define-read-only (get-emergency-contacts (user principal))
    (map-get? emergency-contacts user)
)

(define-read-only (get-shelter-request (request-id uint))
    (map-get? shelter-requests request-id)
)

(define-read-only (get-user-assignments (user principal))
    (map-get? user-assignments user)
)

(define-read-only (get-need-assessment (user principal))
    (map-get? need-assessments user)
)

(define-read-only (get-user-documents (user principal))
    (map-get? user-documents user)
)

(define-read-only (get-user-consent (user principal))
    (map-get? user-consent user)
)

(define-read-only (get-system-stats)
    {
        total-users: (var-get total-users),
        active-users: (var-get total-active-users),
        total-requests: (var-get total-shelter-requests),
        emergency-alert: (var-get emergency-alert-active)
    }
)

(define-read-only (calculate-priority-score (user principal))
    (let
        (
            (profile (map-get? user-profiles user))
            (assessment (map-get? need-assessments user))
        )
        (match profile
            user-profile
            (match assessment
                user-assessment
                (let
                    (
                        (base-score u50)
                        (age-factor (if (or (< (get age user-profile) u18) (> (get age user-profile) u65)) u10 u0))
                        (family-factor (* (get family-size user-profile) u5))
                        (health-factor (if (or (get has-disabilities user-profile) (> (len (get medical-conditions user-profile)) u0)) u15 u0))
                        (urgency-factor (* (get housing-urgency user-assessment) u5))
                    )
                    (+ base-score age-factor family-factor health-factor urgency-factor)
                )
                u50 ;; Default if no assessment
            )
            u25 ;; Default if no profile
        )
    )
)

(define-read-only (is-user-registered (user principal))
    (is-some (map-get? user-profiles user))
)

(define-read-only (get-users-by-priority (min-priority uint))
    ;; Simplified implementation - would return list of users
    ;; with priority scores above minimum
    (list tx-sender)
)

;; Public functions

;; User registration
(define-public (register-user 
    (full-name (string-ascii 256))
    (age uint)
    (gender (string-ascii 16))
    (family-size uint)
    (has-children bool)
    (has-elderly bool)
    (has-disabilities bool)
    (medical-conditions (list 5 (string-ascii 64)))
    (languages (list 3 (string-ascii 32)))
)
    (let
        (
            (existing-profile (map-get? user-profiles tx-sender))
        )
        (asserts! (is-none existing-profile) ERR_ALREADY_REGISTERED)
        (asserts! (and (>= age u0) (<= age u120)) ERR_INVALID_AGE)
        
        ;; Create user profile
        (map-set user-profiles tx-sender {
            full-name: full-name,
            age: age,
            gender: gender,
            family-size: family-size,
            has-children: has-children,
            has-elderly: has-elderly,
            has-disabilities: has-disabilities,
            medical-conditions: medical-conditions,
            languages-spoken: languages,
            registration-date: u0,
            last-updated: u0,
            profile-status: "active",
            privacy-level: u3, ;; Default moderate privacy
            verified: false,
            priority-score: u0
        })
        
        ;; Initialize user assignments
        (map-set user-assignments tx-sender {
            current-assignment-id: none,
            assignment-history: (list),
            total-assignments: u0,
            current-shelter-id: none,
            assignment-status: "unassigned",
            last-assignment-date: none
        })
        
        ;; Initialize consent with default values
        (map-set user-consent tx-sender {
            data-sharing-consent: false,
            location-sharing-consent: false,
            emergency-contact-consent: false,
            medical-info-sharing: false,
            photo-consent: false,
            consent-date: u0,
            consent-updated: u0
        })
        
        ;; Update global stats
        (var-set total-users (+ (var-get total-users) u1))
        (var-set total-active-users (+ (var-get total-active-users) u1))
        
        (ok true)
    )
)

;; Update user location
(define-public (update-location 
    (current-location (string-ascii 512))
    (latitude int)
    (longitude int)
    (preferred-region (string-ascii 256))
    (mobility-restrictions bool)
    (transportation-needed bool)
    (max-travel-distance uint)
)
    (let
        (
            (profile (unwrap! (map-get? user-profiles tx-sender) ERR_USER_NOT_FOUND))
        )
        (asserts! (is-eq (get profile-status profile) "active") ERR_INVALID_STATUS)
        
        (map-set user-locations tx-sender {
            current-location: current-location,
            coordinates: { latitude: latitude, longitude: longitude },
            preferred-region: preferred-region,
            mobility-restrictions: mobility-restrictions,
            transportation-needed: transportation-needed,
            max-travel-distance: max-travel-distance,
            location-updated: u0
        })
        (ok true)
    )
)

;; Set emergency contacts
(define-public (set-emergency-contacts 
    (primary-name (string-ascii 256))
    (primary-phone (string-ascii 32))
    (primary-relationship (string-ascii 64))
    (secondary-name (optional (string-ascii 256)))
    (secondary-phone (optional (string-ascii 32)))
    (secondary-relationship (optional (string-ascii 64)))
    (local-authority (optional (string-ascii 256)))
)
    (let
        (
            (profile (unwrap! (map-get? user-profiles tx-sender) ERR_USER_NOT_FOUND))
        )
        (asserts! (is-eq (get profile-status profile) "active") ERR_INVALID_STATUS)
        
        (map-set emergency-contacts tx-sender {
            primary-name: primary-name,
            primary-phone: primary-phone,
            primary-relationship: primary-relationship,
            secondary-name: secondary-name,
            secondary-phone: secondary-phone,
            secondary-relationship: secondary-relationship,
            local-authority-contact: local-authority
        })
        (ok true)
    )
)

;; Submit shelter request
(define-public (submit-shelter-request
    (request-type (string-ascii 32))
    (urgency-level (string-ascii 16))
    (special-requirements (list 5 (string-ascii 64)))
    (preferred-shelter-type (string-ascii 64))
    (accommodation-needs (list 3 (string-ascii 64)))
    (notes (optional (string-ascii 512)))
)
    (let
        (
            (profile (unwrap! (map-get? user-profiles tx-sender) ERR_USER_NOT_FOUND))
            (request-id (var-get next-request-id))
        )
        (asserts! (is-eq (get profile-status profile) "active") ERR_INVALID_STATUS)
        
        ;; Create shelter request
        (map-set shelter-requests request-id {
            user-principal: tx-sender,
            request-type: request-type,
            urgency-level: urgency-level,
            special-requirements: special-requirements,
            preferred-shelter-type: preferred-shelter-type,
            accommodation-needs: accommodation-needs,
            requested-at: u0,
            status: "pending",
            assigned-shelter-id: none,
            notes: notes
        })
        
        ;; Update counters
        (var-set next-request-id (+ request-id u1))
        (var-set total-shelter-requests (+ (var-get total-shelter-requests) u1))
        
        (ok request-id)
    )
)

;; Conduct needs assessment
(define-public (conduct-needs-assessment
    (user principal)
    (housing-urgency uint)
    (financial-resources uint)
    (support-network uint)
    (health-status uint)
    (safety-concerns (list 3 (string-ascii 64)))
    (additional-vulnerabilities (list 5 (string-ascii 64)))
)
    (let
        (
            (profile (unwrap! (map-get? user-profiles user) ERR_USER_NOT_FOUND))
        )
        ;; Only contract owner or user themselves can conduct assessment
        (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-eq tx-sender user)) ERR_UNAUTHORIZED)
        
        (map-set need-assessments user {
            housing-urgency: housing-urgency,
            financial-resources: financial-resources,
            support-network: support-network,
            health-status: health-status,
            safety-concerns: safety-concerns,
            additional-vulnerabilities: additional-vulnerabilities,
            assessment-date: u0,
            assessed-by: (some tx-sender),
            review-required: false
        })
        
        ;; Update priority score in profile
        (let
            (
                (new-priority (calculate-priority-score user))
            )
            (map-set user-profiles user
                (merge profile { priority-score: new-priority })
            )
        )
        
        (ok true)
    )
)

;; Update user consent
(define-public (update-consent
    (data-sharing bool)
    (location-sharing bool)
    (emergency-contact bool)
    (medical-info bool)
    (photo bool)
)
    (let
        (
            (profile (unwrap! (map-get? user-profiles tx-sender) ERR_USER_NOT_FOUND))
        )
        (map-set user-consent tx-sender {
            data-sharing-consent: data-sharing,
            location-sharing-consent: location-sharing,
            emergency-contact-consent: emergency-contact,
            medical-info-sharing: medical-info,
            photo-consent: photo,
            consent-date: u0,
            consent-updated: u0
        })
        (ok true)
    )
)

;; Verify user identity
(define-public (verify-user (user principal))
    (let
        (
            (profile (unwrap! (map-get? user-profiles user) ERR_USER_NOT_FOUND))
        )
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        
        (map-set user-profiles user
            (merge profile { verified: true })
        )
        (ok true)
    )
)

;; Update profile status
(define-public (update-profile-status (user principal) (new-status (string-ascii 16)))
    (let
        (
            (profile (unwrap! (map-get? user-profiles user) ERR_USER_NOT_FOUND))
        )
        (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-eq tx-sender user)) ERR_UNAUTHORIZED)
        
        (map-set user-profiles user
            (merge profile { 
                profile-status: new-status,
                last-updated: u0
            })
        )
        
        ;; Update active user count
        (if (is-eq new-status "active")
            (var-set total-active-users (+ (var-get total-active-users) u1))
            (if (is-eq (get profile-status profile) "active")
                (var-set total-active-users (- (var-get total-active-users) u1))
                true
            )
        )
        
        (ok true)
    )
)

;; Emergency alert system
(define-public (activate-emergency-alert)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set emergency-alert-active true)
        (ok true)
    )
)

(define-public (deactivate-emergency-alert)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set emergency-alert-active false)
        (ok true)
    )
)

