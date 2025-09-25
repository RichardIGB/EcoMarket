;; EcoMarket - Decentralized Sustainable Goods Marketplace Platform Smart Contract
;; A platform for vendors to list eco-friendly products, connect with conscious consumers, and monetize sustainability

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))

;; Data Variables
(define-data-var next-product-id uint u1)
(define-data-var marketplace-fee uint u1000000) ;; 1 STX in microSTX

;; Data Maps
(define-map vendor-profiles 
  { vendor-wallet: principal }
  {
    vendor-name: (string-ascii 50),
    sustainability-statement: (string-utf8 500),
    eco-rating: uint,
    products-count: uint,
    customers-count: uint,
    subscriptions-count: uint,
    onboarded-at: uint,
    is-verified: bool
  }
)

(define-map product-catalog
  { product-id: uint }
  {
    vendor: principal,
    product-description: (string-utf8 2000),
    reviews-count: uint,
    page-visits: uint,
    listed-at: uint,
    revenue-total: uint,
    is-featured: bool
  }
)

(define-map customer-relationships
  { customer: principal, vendor: principal }
  { subscribed-at: uint }
)

(define-map product-reviews
  { product-id: uint, reviewer: principal }
  { reviewed-at: uint }
)

(define-map product-purchases
  { product-id: uint, buyer: principal }
  { purchase-amount: uint, bought-at: uint }
)

(define-map vendor-metrics
  { vendor-wallet: principal }
  {
    total-sales-received: uint,
    total-purchases-made: uint,
    stx-balance-record: uint,
    marketplace-tenure: uint
  }
)

;; Helper Functions
(define-private (is-valid-vendor-name (vendor-name (string-ascii 50)))
  (and 
    (> (len vendor-name) u2)
    (< (len vendor-name) u51)
  )
)

(define-private (calculate-eco-rating (vendor principal))
  (let (
    (vendor-data (unwrap! (map-get? vendor-profiles { vendor-wallet: vendor }) u0))
    (metrics (default-to 
      { total-sales-received: u0, total-purchases-made: u0, stx-balance-record: u0, marketplace-tenure: u0 }
      (map-get? vendor-metrics { vendor-wallet: vendor })
    ))
  )
  (+
    ;; Base rating from products and marketplace activity
    (* (get products-count vendor-data) u10)
    (* (get customers-count vendor-data) u5)
    ;; Sales received adds to eco-rating
    (/ (get total-sales-received metrics) u1000000)
    ;; STX balance contributes to eco-rating
    (/ (get stx-balance-record metrics) u10000000)
    ;; Marketplace tenure bonus
    (/ (get marketplace-tenure metrics) u1000)
  ))
)

;; Public Functions

;; Join EcoMarket
(define-public (register-vendor (vendor-name (string-ascii 50)) (sustainability-statement (string-utf8 500)))
  (let (
    (current-block burn-block-height)
  )
    (asserts! (is-valid-vendor-name vendor-name) err-invalid-input)
    (asserts! (is-none (map-get? vendor-profiles { vendor-wallet: tx-sender })) err-already-exists)
    
    (map-set vendor-profiles 
      { vendor-wallet: tx-sender }
      {
        vendor-name: vendor-name,
        sustainability-statement: sustainability-statement,
        eco-rating: u0,
        products-count: u0,
        customers-count: u0,
        subscriptions-count: u0,
        onboarded-at: current-block,
        is-verified: false
      }
    )
    
    (map-set vendor-metrics
      { vendor-wallet: tx-sender }
      {
        total-sales-received: u0,
        total-purchases-made: u0,
        stx-balance-record: (stx-get-balance tx-sender),
        marketplace-tenure: u0
      }
    )
    
    (ok true)
  )
)

;; List a new product
(define-public (list-product (product-description (string-utf8 2000)))
  (let (
    (product-id (var-get next-product-id))
    (current-block burn-block-height)
    (vendor-data (unwrap! (map-get? vendor-profiles { vendor-wallet: tx-sender }) err-not-found))
  )
    (asserts! (> (len product-description) u0) err-invalid-input)
    (asserts! (<= (len product-description) u2000) err-invalid-input)
    
    ;; Create the product listing
    (map-set product-catalog
      { product-id: product-id }
      {
        vendor: tx-sender,
        product-description: product-description,
        reviews-count: u0,
        page-visits: u0,
        listed-at: current-block,
        revenue-total: u0,
        is-featured: false
      }
    )
    
    ;; Update vendor product count
    (map-set vendor-profiles
      { vendor-wallet: tx-sender }
      (merge vendor-data { products-count: (+ (get products-count vendor-data) u1) })
    )
    
    ;; Increment product ID counter
    (var-set next-product-id (+ product-id u1))
    
    ;; Update eco-rating
    (try! (update-eco-rating tx-sender))
    
    (ok product-id)
  )
)

;; Subscribe to a vendor
(define-public (subscribe-to-vendor (vendor-to-follow principal))
  (let (
    (customer-data (unwrap! (map-get? vendor-profiles { vendor-wallet: tx-sender }) err-not-found))
    (vendor-data (unwrap! (map-get? vendor-profiles { vendor-wallet: vendor-to-follow }) err-not-found))
    (current-block burn-block-height)
  )
    (asserts! (not (is-eq tx-sender vendor-to-follow)) err-invalid-input)
    (asserts! (is-none (map-get? customer-relationships { customer: tx-sender, vendor: vendor-to-follow })) err-already-exists)
    
    ;; Create subscription relationship
    (map-set customer-relationships
      { customer: tx-sender, vendor: vendor-to-follow }
      { subscribed-at: current-block }
    )
    
    ;; Update customer's subscriptions count
    (map-set vendor-profiles
      { vendor-wallet: tx-sender }
      (merge customer-data { subscriptions-count: (+ (get subscriptions-count customer-data) u1) })
    )
    
    ;; Update vendor's customers count
    (map-set vendor-profiles
      { vendor-wallet: vendor-to-follow }
      (merge vendor-data { customers-count: (+ (get customers-count vendor-data) u1) })
    )
    
    ;; Update eco-ratings
    (try! (update-eco-rating tx-sender))
    (try! (update-eco-rating vendor-to-follow))
    
    (ok true)
  )
)

;; Review a product
(define-public (review-product (product-id uint))
  (let (
    (product-data (unwrap! (map-get? product-catalog { product-id: product-id }) err-not-found))
    (current-block burn-block-height)
  )
    (asserts! (is-some (map-get? vendor-profiles { vendor-wallet: tx-sender })) err-unauthorized)
    (asserts! (is-none (map-get? product-reviews { product-id: product-id, reviewer: tx-sender })) err-already-exists)
    
    ;; Create review record
    (map-set product-reviews
      { product-id: product-id, reviewer: tx-sender }
      { reviewed-at: current-block }
    )
    
    ;; Update product reviews count
    (map-set product-catalog
      { product-id: product-id }
      (merge product-data { reviews-count: (+ (get reviews-count product-data) u1) })
    )
    
    ;; Update vendor's eco-rating
    (try! (update-eco-rating (get vendor product-data)))
    
    (ok true)
  )
)

;; Purchase product from vendor
(define-public (purchase-product (product-id uint) (purchase-amount uint))
  (let (
    (product-data (unwrap! (map-get? product-catalog { product-id: product-id }) err-not-found))
    (vendor (get vendor product-data))
    (current-block burn-block-height)
    (buyer-metrics (default-to 
      { total-sales-received: u0, total-purchases-made: u0, stx-balance-record: u0, marketplace-tenure: u0 }
      (map-get? vendor-metrics { vendor-wallet: tx-sender })
    ))
    (vendor-metrics-data (default-to 
      { total-sales-received: u0, total-purchases-made: u0, stx-balance-record: u0, marketplace-tenure: u0 }
      (map-get? vendor-metrics { vendor-wallet: vendor })
    ))
  )
    (asserts! (> purchase-amount u0) err-invalid-input)
    (asserts! (not (is-eq tx-sender vendor)) err-invalid-input)
    
    ;; Transfer STX to vendor
    (try! (stx-transfer? purchase-amount tx-sender vendor))
    
    ;; Record the purchase transaction
    (map-set product-purchases
      { product-id: product-id, buyer: tx-sender }
      { purchase-amount: purchase-amount, bought-at: current-block }
    )
    
    ;; Update product revenue total
    (map-set product-catalog
      { product-id: product-id }
      (merge product-data { revenue-total: (+ (get revenue-total product-data) purchase-amount) })
    )
    
    ;; Update buyer metrics
    (map-set vendor-metrics
      { vendor-wallet: tx-sender }
      (merge buyer-metrics { total-purchases-made: (+ (get total-purchases-made buyer-metrics) purchase-amount) })
    )
    
    ;; Update vendor metrics
    (map-set vendor-metrics
      { vendor-wallet: vendor }
      (merge vendor-metrics-data { total-sales-received: (+ (get total-sales-received vendor-metrics-data) purchase-amount) })
    )
    
    ;; Update eco-ratings
    (try! (update-eco-rating tx-sender))
    (try! (update-eco-rating vendor))
    
    (ok true)
  )
)

;; Update vendor eco-rating
(define-private (update-eco-rating (vendor principal))
  (let (
    (vendor-data (unwrap! (map-get? vendor-profiles { vendor-wallet: vendor }) (err u0)))
    (new-rating (calculate-eco-rating vendor))
  )
    (map-set vendor-profiles
      { vendor-wallet: vendor }
      (merge vendor-data { eco-rating: new-rating })
    )
    (ok new-rating)
  )
)

;; Read-only functions

;; Get vendor profile
(define-read-only (get-vendor-profile (vendor principal))
  (map-get? vendor-profiles { vendor-wallet: vendor })
)

;; Get product details
(define-read-only (get-product (product-id uint))
  (map-get? product-catalog { product-id: product-id })
)

;; Check if customer subscribes to a vendor
(define-read-only (is-subscribed (customer principal) (vendor principal))
  (is-some (map-get? customer-relationships { customer: customer, vendor: vendor }))
)

;; Get vendor metrics
(define-read-only (get-vendor-metrics (vendor principal))
  (map-get? vendor-metrics { vendor-wallet: vendor })
)

;; Check if user reviewed a product
(define-read-only (has-reviewed-product (product-id uint) (reviewer principal))
  (is-some (map-get? product-reviews { product-id: product-id, reviewer: reviewer }))
)

;; Get current product ID counter
(define-read-only (get-next-product-id)
  (var-get next-product-id))