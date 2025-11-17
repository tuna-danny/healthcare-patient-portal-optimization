(define-constant PORTAL_ADMIN tx-sender)

(define-data-var user-registrations uint u0)
(define-data-var total-satisfaction-score uint u0)

(define-map patient-profiles
    { patient-id: principal }
    { registration-date: uint, status: (string-ascii 20), access-level: uint }
)

(define-map portal-features
    { feature-id: uint }
    { name: (string-ascii 100), enabled: bool, adoption-rate: uint }
)

(define-map satisfaction-records
    { patient-id: principal, feedback-id: uint }
    { rating: uint, category: (string-ascii 50), feedback-date: uint }
)

(define-map usability-metrics
    { metric-id: uint }
    { feature-id: uint, difficulty-score: uint, test-results: uint }
)

(define-public (register-patient (patient-id principal))
    (begin
        (map-set patient-profiles
            { patient-id: patient-id }
            { registration-date: u1, status: "active", access-level: u1 }
        )
        (var-set user-registrations (+ (var-get user-registrations) u1))
        (ok true)
    )
)

(define-public (enable-portal-feature (feature-id uint) (name (string-ascii 100)))
    (begin
        (asserts! (is-eq tx-sender PORTAL_ADMIN) (err u1))
        (map-set portal-features
            { feature-id: feature-id }
            { name: name, enabled: true, adoption-rate: u0 }
        )
        (ok true)
    )
)

(define-public (submit-satisfaction-feedback (patient-id principal) (feedback-id uint) (rating uint) (category (string-ascii 50)))
    (begin
        (asserts! (and (>= rating u1) (<= rating u10)) (err u2))
        (map-set satisfaction-records
            { patient-id: patient-id, feedback-id: feedback-id }
            { rating: rating, category: category, feedback-date: u1 }
        )
        (var-set total-satisfaction-score (+ (var-get total-satisfaction-score) rating))
        (ok true)
    )
)

(define-public (record-usability-test (metric-id uint) (feature-id uint) (difficulty-score uint))
    (begin
        (asserts! (<= difficulty-score u100) (err u3))
        (map-set usability-metrics
            { metric-id: metric-id }
            { feature-id: feature-id, difficulty-score: difficulty-score, test-results: u1 }
        )
        (ok true)
    )
)

(define-read-only (get-patient-profile (patient-id principal))
    (map-get? patient-profiles { patient-id: patient-id })
)

(define-read-only (get-portal-feature (feature-id uint))
    (map-get? portal-features { feature-id: feature-id })
)

(define-read-only (get-user-registrations)
    (var-get user-registrations)
)

(define-read-only (get-avg-satisfaction)
    (if (> (var-get user-registrations) u0)
        (/ (var-get total-satisfaction-score) (var-get user-registrations))
        u0
    )
)

