;; title: PlanetaryDAO
;; version: 1.0.0
;; summary: Earth-focused coordination platform for planetary initiatives
;; description: A DAO for planetary initiative prioritization with blockchain impact
;;              assessment oracles and transparent treasury distribution mechanisms

;; traits
;;

;; token definitions
;;

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-member (err u101))
(define-constant err-already-member (err u102))
(define-constant err-invalid-proposal (err u103))
(define-constant err-already-voted (err u104))
(define-constant err-proposal-not-active (err u105))
(define-constant err-proposal-not-passed (err u106))
(define-constant err-insufficient-funds (err u107))
(define-constant err-unauthorized-oracle (err u108))
(define-constant err-proposal-not-executable (err u109))
(define-constant err-invalid-amount (err u110))

;; Governance parameters
(define-constant min-voting-period u144) ;; ~24 hours in blocks
(define-constant quorum-percentage u20) ;; 20% of members must vote
(define-constant pass-threshold u51) ;; 51% approval required

;; data vars
(define-data-var proposal-count uint u0)
(define-data-var member-count uint u0)
(define-data-var treasury-balance uint u0)
(define-data-var oracle-count uint u0)

;; data maps

;; Members: track DAO membership and voting power
(define-map members
    principal
    {
        joined-at: uint,
        voting-power: uint,
        proposals-created: uint,
        is-active: bool
    }
)

;; Proposals: planetary initiatives submitted for prioritization
(define-map proposals
    uint
    {
        proposer: principal,
        title: (string-ascii 100),
        description: (string-utf8 500),
        category: (string-ascii 50),
        funding-amount: uint,
        impact-metrics: (string-utf8 200),
        created-at: uint,
        voting-ends-at: uint,
        votes-for: uint,
        votes-against: uint,
        total-voters: uint,
        executed: bool,
        status: (string-ascii 20)
    }
)

;; Track individual votes
(define-map votes
    {proposal-id: uint, voter: principal}
    {vote: bool, voting-power: uint}
)

;; Impact Oracles: authorized validators for impact assessment
(define-map impact-oracles
    principal
    {
        authorized-at: uint,
        assessments-completed: uint,
        is-active: bool,
        reputation-score: uint
    }
)

;; Impact Assessments: blockchain-based impact tracking
(define-map impact-assessments
    uint ;; proposal-id
    {
        oracle: principal,
        carbon-impact: int, ;; Positive or negative carbon impact
        biodiversity-score: uint,
        community-benefit: uint,
        assessment-date: uint,
        verified: bool,
        ipfs-hash: (string-ascii 100) ;; Link to detailed assessment
    }
)

;; Treasury Distributions: track transparent fund allocation
(define-map treasury-distributions
    uint
    {
        proposal-id: uint,
        recipient: principal,
        amount: uint,
        distributed-at: uint,
        purpose: (string-utf8 500)
    }
)

(define-data-var distribution-count uint u0)

;; public functions

;; Join the DAO as a member
(define-public (join-dao)
    (begin
        (asserts! (is-none (map-get? members tx-sender)) err-already-member)
        (map-set members tx-sender {
            joined-at: stacks-block-height,
            voting-power: u1,
            proposals-created: u0,
            is-active: true
        })
        (var-set member-count (+ (var-get member-count) u1))
        (ok true)
    )
)

;; Create a new planetary initiative proposal
(define-public (create-proposal
    (title (string-ascii 100))
    (description (string-utf8 500))
    (category (string-ascii 50))
    (funding-amount uint)
    (impact-metrics (string-utf8 200))
)
    (let
        (
            (caller tx-sender)
            (current-height stacks-block-height)
            (new-proposal-id (+ (var-get proposal-count) u1))
            (member-data (unwrap! (map-get? members caller) err-not-member))
        )
        (asserts! (get is-active member-data) err-not-member)
        (asserts! (> funding-amount u0) err-invalid-amount)

        (map-set proposals new-proposal-id {
            proposer: caller,
            title: title,
            description: description,
            category: category,
            funding-amount: funding-amount,
            impact-metrics: impact-metrics,
            created-at: current-height,
            voting-ends-at: (+ current-height min-voting-period),
            votes-for: u0,
            votes-against: u0,
            total-voters: u0,
            executed: false,
            status: "active"
        })

        ;; Update member's proposal count
        (map-set members caller
            (merge member-data {proposals-created: (+ (get proposals-created member-data) u1)})
        )

        (var-set proposal-count new-proposal-id)
        (ok new-proposal-id)
    )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
    (let
        (
            (caller tx-sender)
            (current-height stacks-block-height)
            (proposal (unwrap! (map-get? proposals proposal-id) err-invalid-proposal))
            (member-data (unwrap! (map-get? members caller) err-not-member))
            (voter-power (get voting-power member-data))
        )
        ;; Validations
        (asserts! (get is-active member-data) err-not-member)
        (asserts! (is-eq (get status proposal) "active") err-proposal-not-active)
        (asserts! (<= current-height (get voting-ends-at proposal)) err-proposal-not-active)
        (asserts! (is-none (map-get? votes {proposal-id: proposal-id, voter: caller})) err-already-voted)

        ;; Record vote
        (map-set votes {proposal-id: proposal-id, voter: caller} {
            vote: vote-for,
            voting-power: voter-power
        })

        ;; Update proposal vote counts
        (map-set proposals proposal-id
            (merge proposal {
                votes-for: (if vote-for (+ (get votes-for proposal) voter-power) (get votes-for proposal)),
                votes-against: (if vote-for (get votes-against proposal) (+ (get votes-against proposal) voter-power)),
                total-voters: (+ (get total-voters proposal) u1)
            })
        )

        (ok true)
    )
)

;; Execute a passed proposal and distribute funds
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (current-height stacks-block-height)
            (proposal (unwrap! (map-get? proposals proposal-id) err-invalid-proposal))
            (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
            (approval-rate (if (> total-votes u0)
                (* (/ (get votes-for proposal) total-votes) u100)
                u0))
            (quorum-met (>= (* (get total-voters proposal) u100)
                           (* (var-get member-count) quorum-percentage)))
        )
        ;; Validations
        (asserts! (> current-height (get voting-ends-at proposal)) err-proposal-not-executable)
        (asserts! (not (get executed proposal)) err-proposal-not-executable)
        (asserts! quorum-met err-proposal-not-passed)
        (asserts! (>= approval-rate pass-threshold) err-proposal-not-passed)
        (asserts! (>= (var-get treasury-balance) (get funding-amount proposal)) err-insufficient-funds)

        ;; Mark proposal as executed
        (map-set proposals proposal-id
            (merge proposal {
                executed: true,
                status: "executed"
            })
        )

        ;; Record treasury distribution
        (let
            (
                (new-dist-id (+ (var-get distribution-count) u1))
            )
            (map-set treasury-distributions new-dist-id {
                proposal-id: proposal-id,
                recipient: (get proposer proposal),
                amount: (get funding-amount proposal),
                distributed-at: current-height,
                purpose: (get description proposal)
            })
            (var-set distribution-count new-dist-id)
        )

        ;; Update treasury balance
        (var-set treasury-balance (- (var-get treasury-balance) (get funding-amount proposal)))

        (ok true)
    )
)

;; Add funds to the treasury
(define-public (fund-treasury (amount uint))
    (begin
        (asserts! (> amount u0) err-invalid-amount)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (var-set treasury-balance (+ (var-get treasury-balance) amount))
        (ok true)
    )
)

;; Authorize an impact assessment oracle
(define-public (authorize-oracle (oracle principal))
    (let
        (
            (current-height stacks-block-height)
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set impact-oracles oracle {
            authorized-at: current-height,
            assessments-completed: u0,
            is-active: true,
            reputation-score: u100
        })
        (var-set oracle-count (+ (var-get oracle-count) u1))
        (ok true)
    )
)

;; Submit impact assessment (oracle only)
(define-public (submit-impact-assessment
    (proposal-id uint)
    (carbon-impact int)
    (biodiversity-score uint)
    (community-benefit uint)
    (ipfs-hash (string-ascii 100))
)
    (let
        (
            (caller tx-sender)
            (current-height stacks-block-height)
            (oracle-data (unwrap! (map-get? impact-oracles caller) err-unauthorized-oracle))
        )
        (asserts! (get is-active oracle-data) err-unauthorized-oracle)
        (asserts! (is-some (map-get? proposals proposal-id)) err-invalid-proposal)

        ;; Record impact assessment
        (map-set impact-assessments proposal-id {
            oracle: caller,
            carbon-impact: carbon-impact,
            biodiversity-score: biodiversity-score,
            community-benefit: community-benefit,
            assessment-date: current-height,
            verified: true,
            ipfs-hash: ipfs-hash
        })

        ;; Update oracle stats
        (map-set impact-oracles caller
            (merge oracle-data {
                assessments-completed: (+ (get assessments-completed oracle-data) u1)
            })
        )

        (ok true)
    )
)

;; Increase member voting power (governance action)
(define-public (increase-voting-power (member principal) (additional-power uint))
    (let
        (
            (member-data (unwrap! (map-get? members member) err-not-member))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set members member
            (merge member-data {
                voting-power: (+ (get voting-power member-data) additional-power)
            })
        )
        (ok true)
    )
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

;; Get member details
(define-read-only (get-member (member principal))
    (map-get? members member)
)

;; Get impact assessment
(define-read-only (get-impact-assessment (proposal-id uint))
    (map-get? impact-assessments proposal-id)
)

;; Get oracle details
(define-read-only (get-oracle (oracle principal))
    (map-get? impact-oracles oracle)
)

;; Get treasury balance
(define-read-only (get-treasury-balance)
    (ok (var-get treasury-balance))
)

;; Get total members
(define-read-only (get-member-count)
    (ok (var-get member-count))
)

;; Get total proposals
(define-read-only (get-proposal-count)
    (ok (var-get proposal-count))
)

;; Check if proposal passed
(define-read-only (check-proposal-status (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-invalid-proposal))
            (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
            (approval-rate (if (> total-votes u0)
                (* (/ (get votes-for proposal) total-votes) u100)
                u0))
            (quorum-met (>= (* (get total-voters proposal) u100)
                           (* (var-get member-count) quorum-percentage)))
        )
        (ok {
            passed: (and quorum-met (>= approval-rate pass-threshold)),
            approval-rate: approval-rate,
            quorum-met: quorum-met,
            votes-for: (get votes-for proposal),
            votes-against: (get votes-against proposal),
            total-voters: (get total-voters proposal)
        })
    )
)

;; Get vote details
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes {proposal-id: proposal-id, voter: voter})
)

;; Get distribution details
(define-read-only (get-distribution (distribution-id uint))
    (map-get? treasury-distributions distribution-id)
)

;; private functions
;;
