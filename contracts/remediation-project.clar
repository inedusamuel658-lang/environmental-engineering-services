;; Environmental Remediation Project Management
;; Handles site investigations, remediation design, permitting, and construction oversight

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-already-exists (err u104))

(define-map remediation-sites
    uint
    {
        site-address: (string-ascii 200),
        contamination-type: (string-ascii 100),
        project-manager: principal,
        client: principal,
        status: (string-ascii 30),
        registration-date: uint
    }
)

(define-map site-investigations
    { site-id: uint, investigation-id: uint }
    {
        investigation-type: (string-ascii 50),
        findings: (string-ascii 300),
        risk-level: (string-ascii 20),
        completed-date: uint,
        investigator: principal
    }
)

(define-map remediation-designs
    uint
    {
        site-id: uint,
        design-approach: (string-ascii 200),
        estimated-duration: uint,
        design-engineer: principal,
        approved: bool,
        design-date: uint
    }
)

(define-map regulatory-permits
    { site-id: uint, permit-id: uint }
    {
        permit-type: (string-ascii 100),
        issuing-agency: (string-ascii 100),
        issue-date: uint,
        expiry-date: uint,
        status: (string-ascii 20)
    }
)

(define-map construction-oversight
    { site-id: uint, report-id: uint }
    {
        report-date: uint,
        progress-percentage: uint,
        inspector: principal,
        observations: (string-ascii 300),
        compliance-status: (string-ascii 20)
    }
)

(define-data-var site-nonce uint u0)
(define-data-var design-nonce uint u0)

(define-read-only (get-site (site-id uint))
    (map-get? remediation-sites site-id)
)

(define-read-only (get-investigation (site-id uint) (investigation-id uint))
    (map-get? site-investigations { site-id: site-id, investigation-id: investigation-id })
)

(define-read-only (get-design (design-id uint))
    (map-get? remediation-designs design-id)
)

(define-read-only (get-permit (site-id uint) (permit-id uint))
    (map-get? regulatory-permits { site-id: site-id, permit-id: permit-id })
)

(define-read-only (get-oversight-report (site-id uint) (report-id uint))
    (map-get? construction-oversight { site-id: site-id, report-id: report-id })
)

(define-public (register-site
    (site-address (string-ascii 200))
    (contamination-type (string-ascii 100))
    (client principal))
    (let
        (
            (site-id (var-get site-nonce))
        )
        (map-set remediation-sites
            site-id
            {
                site-address: site-address,
                contamination-type: contamination-type,
                project-manager: tx-sender,
                client: client,
                status: "investigation",
                registration-date: stacks-block-height
            }
        )
        (var-set site-nonce (+ site-id u1))
        (ok site-id)
    )
)

(define-public (submit-investigation
    (site-id uint)
    (investigation-id uint)
    (investigation-type (string-ascii 50))
    (findings (string-ascii 300))
    (risk-level (string-ascii 20)))
    (let
        (
            (site (unwrap! (map-get? remediation-sites site-id) err-not-found))
        )
        (asserts! (is-eq (get project-manager site) tx-sender) err-unauthorized)
        (map-set site-investigations
            { site-id: site-id, investigation-id: investigation-id }
            {
                investigation-type: investigation-type,
                findings: findings,
                risk-level: risk-level,
                completed-date: stacks-block-height,
                investigator: tx-sender
            }
        )
        (ok true)
    )
)

(define-public (submit-design
    (site-id uint)
    (design-approach (string-ascii 200))
    (estimated-duration uint))
    (let
        (
            (site (unwrap! (map-get? remediation-sites site-id) err-not-found))
            (design-id (var-get design-nonce))
        )
        (asserts! (is-eq (get project-manager site) tx-sender) err-unauthorized)
        (map-set remediation-designs
            design-id
            {
                site-id: site-id,
                design-approach: design-approach,
                estimated-duration: estimated-duration,
                design-engineer: tx-sender,
                approved: false,
                design-date: stacks-block-height
            }
        )
        (var-set design-nonce (+ design-id u1))
        (ok design-id)
    )
)

(define-public (approve-design (design-id uint))
    (let
        (
            (design (unwrap! (map-get? remediation-designs design-id) err-not-found))
            (site (unwrap! (map-get? remediation-sites (get site-id design)) err-not-found))
        )
        (asserts! (is-eq (get client site) tx-sender) err-unauthorized)
        (ok (map-set remediation-designs
            design-id
            (merge design { approved: true })
        ))
    )
)

(define-public (register-permit
    (site-id uint)
    (permit-id uint)
    (permit-type (string-ascii 100))
    (issuing-agency (string-ascii 100))
    (validity-duration uint))
    (let
        (
            (site (unwrap! (map-get? remediation-sites site-id) err-not-found))
        )
        (asserts! (is-eq (get project-manager site) tx-sender) err-unauthorized)
        (map-set regulatory-permits
            { site-id: site-id, permit-id: permit-id }
            {
                permit-type: permit-type,
                issuing-agency: issuing-agency,
                issue-date: stacks-block-height,
                expiry-date: (+ stacks-block-height validity-duration),
                status: "active"
            }
        )
        (ok true)
    )
)

(define-public (submit-oversight-report
    (site-id uint)
    (report-id uint)
    (progress-percentage uint)
    (observations (string-ascii 300))
    (compliance-status (string-ascii 20)))
    (let
        (
            (site (unwrap! (map-get? remediation-sites site-id) err-not-found))
        )
        (asserts! (is-eq (get project-manager site) tx-sender) err-unauthorized)
        (asserts! (<= progress-percentage u100) err-invalid-status)
        (map-set construction-oversight
            { site-id: site-id, report-id: report-id }
            {
                report-date: stacks-block-height,
                progress-percentage: progress-percentage,
                inspector: tx-sender,
                observations: observations,
                compliance-status: compliance-status
            }
        )
        (ok true)
    )
)

(define-public (update-site-status (site-id uint) (new-status (string-ascii 30)))
    (let
        (
            (site (unwrap! (map-get? remediation-sites site-id) err-not-found))
        )
        (asserts! (is-eq (get project-manager site) tx-sender) err-unauthorized)
        (ok (map-set remediation-sites
            site-id
            (merge site { status: new-status })
        ))
    )
)


;; title: remediation-project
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

