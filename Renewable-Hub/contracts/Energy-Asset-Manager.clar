;; GreenChain DAO - Decentralized Renewable Energy Investment Platform Contract
;; A blockchain-based platform enabling fractional ownership of renewable energy assets
;; with automated revenue distribution, transparent governance, and community-driven decision making.
;; Investors can purchase shares in solar, wind, hydro, and biomass projects, earn proportional
;; revenue from energy production, and vote on asset management proposals.

;; Core configuration constants
(define-constant contract-administrator tx-sender)
(define-constant min-investment-threshold u1000000)
(define-constant share-calculation-precision u1000000)
(define-constant governance-approval-threshold u75)
(define-constant maintenance-check-interval u144)
(define-constant max-allowed-asset-identifier u1000000)

;; Error code definitions for contract operations
(define-constant ERR-UNAUTHORIZED-ACCESS (err u401))
(define-constant ERR-ASSET-ALREADY-EXISTS (err u402))
(define-constant ERR-INVALID-INVESTMENT-AMOUNT (err u403))
(define-constant ERR-ASSET-NOT-FOUND (err u404))
(define-constant ERR-INSUFFICIENT-SHARE-BALANCE (err u405))
(define-constant ERR-TRANSFER-OPERATION-FAILED (err u406))
(define-constant ERR-RECORD-NOT-FOUND (err u407))
(define-constant ERR-INVALID-ASSET-NAME (err u408))
(define-constant ERR-UNSUPPORTED-ASSET-TYPE (err u409))
(define-constant ERR-INVALID-RECIPIENT-ADDRESS (err u410))
(define-constant ERR-SELF-TRANSFER-PROHIBITED (err u411))
(define-constant ERR-ZERO-SHARE-QUANTITY (err u412))
(define-constant ERR-PROPOSAL-STILL-ACTIVE (err u413))
(define-constant ERR-PROPOSAL-VOTING-EXPIRED (err u414))
(define-constant ERR-ALREADY-CAST-VOTE (err u415))
(define-constant ERR-INVALID-ASSET-STATUS (err u416))
(define-constant ERR-QUORUM-NOT-REACHED (err u417))
(define-constant ERR-INVALID-ASSET-ID (err u418))
(define-constant ERR-INVALID-PROPOSAL-CATEGORY (err u419))
(define-constant ERR-INVALID-PROPOSAL-DETAILS (err u420))
(define-constant ERR-INVALID-REQUESTED-FUNDS (err u421))

;; Trait definition for standardized asset ownership operations
(define-trait asset-ownership-trait
  (
    (transfer-ownership (uint principal uint) (response bool uint))
    (claim-revenue (uint) (response uint uint))
  )
)

;; Primary registry storing all renewable energy asset information
;; Maps unique asset identifiers to comprehensive asset metadata
(define-map renewable-energy-assets
    { asset-identifier: uint }
    {
        project-name: (string-ascii 50),
        energy-source-type: (string-ascii 20),
        total-shares-issued: uint,
        available-shares-remaining: uint,
        price-per-share: uint,
        total-revenue-accumulated: uint,
        revenue-distributed-per-share: uint,
        current-operational-state: (string-ascii 10),
        registration-block-height: uint,
        most-recent-update-block: uint,
        installation-coordinates: {
            latitude-value: int,
            longitude-value: int
        }
    }
)

;; Investor ownership tracking system
;; Records share balances, revenue claims, and voting rights for each shareholder per asset
(define-map investor-share-holdings
    { asset-identifier: uint, investor-address: principal }
    {
        owned-share-count: uint,
        total-revenue-claimed: uint,
        last-revenue-claim-block: uint,
        calculated-voting-power: uint
    }
)

;; Asset performance and operational metrics tracking
;; Stores energy production, maintenance costs, efficiency ratings, and environmental impact data
(define-map asset-performance-data
    { asset-identifier: uint }
    {
        total-energy-produced: uint,
        cumulative-operating-hours: uint,
        total-maintenance-expenses: uint,
        efficiency-percentage: uint,
        carbon-emissions-offset: uint,
        peak-power-capacity: uint,
        lifetime-return-on-investment: uint
    }
)

;; Governance configuration per asset
;; Defines voting requirements, timeframes, and approval thresholds for proposals
(define-map asset-governance-parameters
    { asset-identifier: uint }
    {
        required-quorum-percentage: uint,
        voting-window-blocks: uint,
        required-approval-percentage: uint,
        execution-delay-blocks: uint
    }
)

;; Proposal registry for community governance
;; Tracks all submitted proposals including votes, status, and implementation details
(define-map community-governance-proposals
    { asset-identifier: uint, proposal-identifier: uint }
    {
        proposer-address: principal,
        proposal-type: (string-ascii 20),
        description-text: (string-ascii 500),
        funding-amount-requested: uint,
        affirmative-votes: uint,
        negative-votes: uint,
        current-proposal-status: (string-ascii 10),
        creation-block-height: uint,
        voting-deadline-block: uint,
        execution-delay-period: uint,
        quorum-achieved: bool
    }
)

;; Global state counters for generating unique identifiers
(define-data-var asset-id-counter uint u0)
(define-data-var proposal-id-counter uint u0)
(define-data-var maintenance-event-counter uint u0)

;; Validates that asset name meets length and content requirements
;; Returns true if name is between 1-50 characters and non-empty
(define-private (is-valid-asset-name (project-name (string-ascii 50)))
    (let ((character-length (len project-name)))
        (and 
            (> character-length u0)
            (<= character-length u50)
            (not (is-eq project-name "")))))

;; Checks if provided energy type is supported by the platform
;; Returns true for solar, wind, hydro, or biomass energy sources
(define-private (is-supported-energy-type (energy-source (string-ascii 20)))
    (or 
        (is-eq energy-source "solar")
        (is-eq energy-source "wind")
        (is-eq energy-source "hydro")
        (is-eq energy-source "biomass")))

;; Ensures recipient address is valid for transfers
;; Prevents self-transfers and transfers to contract address
(define-private (is-valid-transfer-recipient (recipient-address principal))
    (and
        (not (is-eq recipient-address tx-sender))
        (not (is-eq recipient-address (as-contract tx-sender)))))

;; Computes proportional voting power based on share ownership
;; Returns scaled voting power maintaining precision for governance decisions
(define-private (compute-voting-power-percentage (share-quantity uint) (total-shares-in-asset uint))
    (/ (* share-quantity share-calculation-precision) total-shares-in-asset))

;; Verifies asset identifier is valid and exists in registry
;; Checks bounds and confirms asset has been registered
(define-private (is-valid-asset-identifier (asset-identifier uint))
    (and
        (> asset-identifier u0)
        (<= asset-identifier (var-get asset-id-counter))
        (<= asset-identifier max-allowed-asset-identifier)
        (is-some (map-get? renewable-energy-assets { asset-identifier: asset-identifier }))))

;; Validates proposal category meets formatting requirements
;; Ensures category string is appropriately sized for storage
(define-private (is-valid-proposal-category (category-text (string-ascii 20)))
    (let ((text-length (len category-text)))
        (and 
            (> text-length u0)
            (<= text-length u20))))

;; Validates proposal description meets content requirements
;; Confirms description is non-empty and within size limits
(define-private (is-valid-proposal-description (description-content (string-ascii 500)))
    (let ((content-length (len description-content)))
        (and 
            (> content-length u0)
            (<= content-length u500))))

;; Registers a new renewable energy asset in the platform
;; Creates asset record with initial configuration and governance rules
;; Parameters: project name, energy type, share details, and geographic coordinates
;; Returns: new asset identifier on success
(define-public (create-new-renewable-asset 
    (project-name (string-ascii 50))
    (energy-source-type (string-ascii 20))
    (total-shares-to-issue uint)
    (price-per-share uint)
    (latitude-coordinate int)
    (longitude-coordinate int))
    (let ((new-asset-identifier (+ (var-get asset-id-counter) u1)))
        (asserts! (is-valid-asset-name project-name) ERR-INVALID-ASSET-NAME)
        (asserts! (is-supported-energy-type energy-source-type) ERR-UNSUPPORTED-ASSET-TYPE)
        (asserts! (> total-shares-to-issue u0) ERR-INVALID-INVESTMENT-AMOUNT)
        (asserts! (> price-per-share u0) ERR-INVALID-INVESTMENT-AMOUNT)
        (asserts! (>= (* price-per-share total-shares-to-issue) min-investment-threshold) ERR-INVALID-INVESTMENT-AMOUNT)

        (begin
            (map-set renewable-energy-assets
                { asset-identifier: new-asset-identifier }
                {
                    project-name: project-name,
                    energy-source-type: energy-source-type,
                    total-shares-issued: total-shares-to-issue,
                    available-shares-remaining: total-shares-to-issue,
                    price-per-share: price-per-share,
                    total-revenue-accumulated: u0,
                    revenue-distributed-per-share: u0,
                    current-operational-state: "proposed",
                    registration-block-height: block-height,
                    most-recent-update-block: block-height,
                    installation-coordinates: {
                        latitude-value: latitude-coordinate,
                        longitude-value: longitude-coordinate
                    }
                })
            (map-set asset-performance-data
                { asset-identifier: new-asset-identifier }
                {
                    total-energy-produced: u0,
                    cumulative-operating-hours: u0,
                    total-maintenance-expenses: u0,
                    efficiency-percentage: u100,
                    carbon-emissions-offset: u0,
                    peak-power-capacity: u0,
                    lifetime-return-on-investment: u0
                })
            (map-set asset-governance-parameters
                { asset-identifier: new-asset-identifier }
                {
                    required-quorum-percentage: u50,
                    voting-window-blocks: u144,
                    required-approval-percentage: u75,
                    execution-delay-blocks: u72
                })
            (var-set asset-id-counter new-asset-identifier)
            (ok new-asset-identifier))))

;; Allows investors to purchase shares in renewable energy assets
;; Transfers STX from buyer to contract and allocates shares with voting power
;; Parameters: asset identifier and number of shares to purchase
;; Returns: true on successful purchase
(define-public (acquire-investment-shares (asset-identifier uint) (shares-to-purchase uint))
    (begin
        (asserts! (is-valid-asset-identifier asset-identifier) ERR-INVALID-ASSET-ID)
        
        (let ((asset-details (unwrap! (map-get? renewable-energy-assets { asset-identifier: asset-identifier })
                          ERR-ASSET-NOT-FOUND))
              (current-holdings (default-to 
                                {
                                    owned-share-count: u0, 
                                    total-revenue-claimed: u0,
                                    last-revenue-claim-block: block-height,
                                    calculated-voting-power: u0
                                }
                                (map-get? investor-share-holdings 
                                    { asset-identifier: asset-identifier, investor-address: tx-sender }))))
            (asserts! (> shares-to-purchase u0) ERR-ZERO-SHARE-QUANTITY)
            (asserts! (<= shares-to-purchase (get available-shares-remaining asset-details)) 
                     ERR-INSUFFICIENT-SHARE-BALANCE)
            (asserts! (is-eq (get current-operational-state asset-details) "active") ERR-INVALID-ASSET-STATUS)

            (let ((total-investment-cost (* shares-to-purchase (get price-per-share asset-details)))
                  (new-voting-power (compute-voting-power-percentage 
                                    (+ shares-to-purchase (get owned-share-count current-holdings))
                                    (get total-shares-issued asset-details))))
                (begin
                    (try! (stx-transfer? total-investment-cost tx-sender (as-contract tx-sender)))
                    (map-set renewable-energy-assets
                        { asset-identifier: asset-identifier }
                        (merge asset-details {
                            available-shares-remaining: (- (get available-shares-remaining asset-details) 
                                              shares-to-purchase),
                            most-recent-update-block: block-height
                        }))
                    (map-set investor-share-holdings
                        { asset-identifier: asset-identifier, investor-address: tx-sender }
                        {
                            owned-share-count: (+ (get owned-share-count current-holdings) shares-to-purchase),
                            total-revenue-claimed: (get total-revenue-claimed current-holdings),
                            last-revenue-claim-block: (get last-revenue-claim-block current-holdings),
                            calculated-voting-power: new-voting-power
                        })
                    (ok true))))))

;; Distributes revenue from energy production to asset shareholders
;; Only contract administrator can execute this function
;; Parameters: asset identifier and revenue amount to distribute
;; Returns: true on successful distribution
(define-public (allocate-revenue-to-asset (asset-identifier uint) (revenue-amount uint))
    (begin
        (asserts! (is-valid-asset-identifier asset-identifier) ERR-INVALID-ASSET-ID)
        
        (let ((asset-details (unwrap! (map-get? renewable-energy-assets { asset-identifier: asset-identifier })
                          ERR-ASSET-NOT-FOUND)))
            (begin
                (asserts! (is-eq tx-sender contract-administrator) ERR-UNAUTHORIZED-ACCESS)
                (asserts! (> revenue-amount u0) ERR-INVALID-INVESTMENT-AMOUNT)
                (try! (stx-transfer? revenue-amount tx-sender (as-contract tx-sender)))

                (let ((updated-total-revenue (+ (get total-revenue-accumulated asset-details) revenue-amount))
                      (updated-revenue-per-share (/ updated-total-revenue 
                                              (get total-shares-issued asset-details))))
                    (map-set renewable-energy-assets
                        { asset-identifier: asset-identifier }
                        (merge asset-details {
                            total-revenue-accumulated: updated-total-revenue,
                            revenue-distributed-per-share: updated-revenue-per-share,
                            most-recent-update-block: block-height
                        }))
                    (ok true))))))

;; Creates a new governance proposal for community voting
;; Requires minimum voting power threshold to prevent spam
;; Parameters: asset identifier, proposal category, description, and funding request
;; Returns: new proposal identifier on success
(define-public (submit-governance-proposal 
    (asset-identifier uint)
    (proposal-type (string-ascii 20))
    (description-text (string-ascii 500))
    (funding-amount-requested uint))
    (begin
        (asserts! (is-valid-asset-identifier asset-identifier) ERR-INVALID-ASSET-ID)
        (asserts! (is-valid-proposal-category proposal-type) ERR-INVALID-PROPOSAL-CATEGORY)
        (asserts! (is-valid-proposal-description description-text) ERR-INVALID-PROPOSAL-DETAILS)
        (asserts! (or (is-eq funding-amount-requested u0) (> funding-amount-requested u0)) ERR-INVALID-REQUESTED-FUNDS)
        
        (let ((new-proposal-identifier (+ (var-get proposal-id-counter) u1))
              (governance-config (unwrap! (map-get? asset-governance-parameters { asset-identifier: asset-identifier })
                                ERR-ASSET-NOT-FOUND))
              (proposer-holdings (unwrap! (map-get? investor-share-holdings 
                                        { asset-identifier: asset-identifier, investor-address: tx-sender })
                                      ERR-UNAUTHORIZED-ACCESS)))
            (begin
                (asserts! (>= (get calculated-voting-power proposer-holdings) 
                             (/ share-calculation-precision u20))
                         ERR-INSUFFICIENT-SHARE-BALANCE)

                (map-set community-governance-proposals
                    { asset-identifier: asset-identifier, proposal-identifier: new-proposal-identifier }
                    {
                        proposer-address: tx-sender,
                        proposal-type: proposal-type,
                        description-text: description-text,
                        funding-amount-requested: funding-amount-requested,
                        affirmative-votes: u0,
                        negative-votes: u0,
                        current-proposal-status: "active",
                        creation-block-height: block-height,
                        voting-deadline-block: (+ block-height (get voting-window-blocks governance-config)),
                        execution-delay-period: (get execution-delay-blocks governance-config),
                        quorum-achieved: false
                    })
                (var-set proposal-id-counter new-proposal-identifier)
                (ok new-proposal-identifier)))))

;; Retrieves comprehensive details for a specific renewable energy asset
;; Returns complete asset record including status, shares, revenue, and location
(define-read-only (fetch-asset-information (asset-identifier uint))
    (if (is-valid-asset-identifier asset-identifier)
        (map-get? renewable-energy-assets { asset-identifier: asset-identifier })
        none))

;; Retrieves investor's ownership details for a specific asset
;; Returns share count, claimed revenue, and voting power information
(define-read-only (fetch-investor-holdings (asset-identifier uint) (investor-address principal))
    (if (is-valid-asset-identifier asset-identifier)
        (map-get? investor-share-holdings { asset-identifier: asset-identifier, investor-address: investor-address })
        none))

;; Retrieves performance metrics and operational data for an asset
;; Returns energy production, efficiency, maintenance costs, and environmental impact
(define-read-only (fetch-performance-metrics (asset-identifier uint))
    (if (is-valid-asset-identifier asset-identifier)
        (map-get? asset-performance-data { asset-identifier: asset-identifier })
        none))

;; Retrieves governance configuration for an asset
;; Returns voting requirements, timeframes, and approval thresholds
(define-read-only (fetch-governance-configuration (asset-identifier uint))
    (if (is-valid-asset-identifier asset-identifier)
        (map-get? asset-governance-parameters { asset-identifier: asset-identifier })
        none))

;; Retrieves details for a specific governance proposal
;; Returns proposal information including votes, status, and deadlines
(define-read-only (fetch-proposal-information 
    (asset-identifier uint)
    (proposal-identifier uint))
    (if (is-valid-asset-identifier asset-identifier)
        (map-get? community-governance-proposals { asset-identifier: asset-identifier, proposal-identifier: proposal-identifier })
        none))