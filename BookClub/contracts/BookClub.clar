;; BookClub - Decentralized Reading Community Platform
;; A blockchain-based platform for book reviews, reading challenges,
;; and literary community engagement

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; Token constants
(define-constant token-name "BookClub Reader Token")
(define-constant token-symbol "BRT")
(define-constant token-decimals u6)
(define-constant token-max-supply u50000000000) ;; 50k tokens with 6 decimals

;; Reward amounts (in micro-tokens)
(define-constant reward-review u3000000) ;; 3 BRT
(define-constant reward-book-finish u5000000) ;; 5 BRT
(define-constant reward-challenge u8000000) ;; 8 BRT
(define-constant reward-milestone u12000000) ;; 12 BRT

;; Data variables
(define-data-var total-supply uint u0)
(define-data-var next-book-id uint u1)
(define-data-var next-challenge-id uint u1)

;; Token balances
(define-map token-balances principal uint)

;; Reader profiles
(define-map reader-profiles
  principal
  {
    username: (string-ascii 32),
    favorite-genre: (string-ascii 16), ;; "fiction", "mystery", "sci-fi", "romance", "non-fiction"
    books-read: uint,
    reviews-written: uint,
    challenges-completed: uint,
    reader-level: uint, ;; 1-10
    join-date: uint
  }
)

;; Book registry
(define-map book-registry
  uint
  {
    title: (string-ascii 64),
    author: (string-ascii 32),
    genre: (string-ascii 16),
    pages: uint,
    isbn: (string-ascii 20),
    submitter: principal,
    verified: bool
  }
)

;; Book reviews
(define-map book-reviews
  { book-id: uint, reviewer: principal }
  {
    rating: uint, ;; 1-10
    review-text: (string-ascii 256),
    review-date: uint,
    helpful-votes: uint
  }
)

;; Reading progress
(define-map reading-progress
  { book-id: uint, reader: principal }
  {
    pages-read: uint,
    start-date: uint,
    completion-date: uint,
    completed: bool
  }
)

;; Reading challenges
(define-map reading-challenges
  uint
  {
    creator: principal,
    challenge-name: (string-ascii 64),
    target-books: uint,
    duration-days: uint,
    participants: uint,
    start-date: uint,
    active: bool
  }
)

;; Challenge participation
(define-map challenge-participation
  { challenge-id: uint, participant: principal }
  {
    books-completed: uint,
    join-date: uint,
    completed: bool
  }
)

;; Reading milestones
(define-map reading-milestones
  { reader: principal, milestone: (string-ascii 16) }
  {
    achievement-date: uint,
    books-count: uint
  }
)

;; Helper function to get or create profile
(define-private (get-or-create-profile (reader principal))
  (match (map-get? reader-profiles reader)
    profile profile
    {
      username: "",
      favorite-genre: "fiction",
      books-read: u0,
      reviews-written: u0,
      challenges-completed: u0,
      reader-level: u1,
      join-date: stacks-block-height
    }
  )
)

;; Token functions
(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (user principal))
  (ok (default-to u0 (map-get? token-balances user)))
)

(define-private (mint-tokens (recipient principal) (amount uint))
  (let (
    (current-balance (default-to u0 (map-get? token-balances recipient)))
    (new-balance (+ current-balance amount))
    (new-total-supply (+ (var-get total-supply) amount))
  )
    (asserts! (<= new-total-supply token-max-supply) err-invalid-input)
    (map-set token-balances recipient new-balance)
    (var-set total-supply new-total-supply)
    (ok amount)
  )
)

;; Add book to registry
(define-public (add-book (title (string-ascii 64)) (author (string-ascii 32)) (genre (string-ascii 16)) (pages uint) (isbn (string-ascii 20)))
  (let (
    (book-id (var-get next-book-id))
  )
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> (len author) u0) err-invalid-input)
    (asserts! (> pages u0) err-invalid-input)
    
    (map-set book-registry book-id {
      title: title,
      author: author,
      genre: genre,
      pages: pages,
      isbn: isbn,
      submitter: tx-sender,
      verified: false
    })
    
    (var-set next-book-id (+ book-id u1))
    (print {action: "book-added", book-id: book-id, submitter: tx-sender})
    (ok book-id)
  )
)

;; Start reading book
(define-public (start-reading (book-id uint))
  (let (
    (book (unwrap! (map-get? book-registry book-id) err-not-found))
  )
    (asserts! (is-none (map-get? reading-progress {book-id: book-id, reader: tx-sender})) err-already-exists)
    
    (map-set reading-progress {book-id: book-id, reader: tx-sender} {
      pages-read: u0,
      start-date: stacks-block-height,
      completion-date: u0,
      completed: false
    })
    
    (print {action: "reading-started", book-id: book-id, reader: tx-sender})
    (ok true)
  )
)

;; Update reading progress
(define-public (update-progress (book-id uint) (pages-read uint))
  (let (
    (book (unwrap! (map-get? book-registry book-id) err-not-found))
    (progress (unwrap! (map-get? reading-progress {book-id: book-id, reader: tx-sender}) err-not-found))
  )
    (asserts! (<= pages-read (get pages book)) err-invalid-input)
    (asserts! (not (get completed progress)) err-invalid-input)
    
    (let (
      (is-completed (is-eq pages-read (get pages book)))
    )
      (map-set reading-progress {book-id: book-id, reader: tx-sender}
        (merge progress {
          pages-read: pages-read,
          completion-date: (if is-completed stacks-block-height (get completion-date progress)),
          completed: is-completed
        })
      )
      
      ;; Update profile if book completed
      (if is-completed
        (let (
          (profile (get-or-create-profile tx-sender))
        )
          (map-set reader-profiles tx-sender
            (merge profile {
              books-read: (+ (get books-read profile) u1),
              reader-level: (+ (get reader-level profile) u1)
            })
          )
          (try! (mint-tokens tx-sender reward-book-finish))
          true
        )
        true
      )
      
      (print {action: "progress-updated", book-id: book-id, reader: tx-sender, pages: pages-read})
      (ok is-completed)
    )
  )
)

;; Write book review
(define-public (write-review (book-id uint) (rating uint) (review-text (string-ascii 256)))
  (let (
    (book (unwrap! (map-get? book-registry book-id) err-not-found))
    (progress (unwrap! (map-get? reading-progress {book-id: book-id, reader: tx-sender}) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (get completed progress) err-unauthorized)
    (asserts! (and (>= rating u1) (<= rating u10)) err-invalid-input)
    (asserts! (is-none (map-get? book-reviews {book-id: book-id, reviewer: tx-sender})) err-already-exists)
    
    (map-set book-reviews {book-id: book-id, reviewer: tx-sender} {
      rating: rating,
      review-text: review-text,
      review-date: stacks-block-height,
      helpful-votes: u0
    })
    
    ;; Update profile
    (map-set reader-profiles tx-sender
      (merge profile {reviews-written: (+ (get reviews-written profile) u1)})
    )
    
    ;; Award review tokens
    (try! (mint-tokens tx-sender reward-review))
    
    (print {action: "review-written", book-id: book-id, reviewer: tx-sender, rating: rating})
    (ok true)
  )
)

;; Create reading challenge
(define-public (create-challenge (challenge-name (string-ascii 64)) (target-books uint) (duration-days uint))
  (let (
    (challenge-id (var-get next-challenge-id))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len challenge-name) u0) err-invalid-input)
    (asserts! (> target-books u0) err-invalid-input)
    (asserts! (and (>= duration-days u7) (<= duration-days u365)) err-invalid-input)
    (asserts! (>= (get reader-level profile) u3) err-unauthorized)
    
    (map-set reading-challenges challenge-id {
      creator: tx-sender,
      challenge-name: challenge-name,
      target-books: target-books,
      duration-days: duration-days,
      participants: u0,
      start-date: stacks-block-height,
      active: true
    })
    
    (var-set next-challenge-id (+ challenge-id u1))
    (print {action: "challenge-created", challenge-id: challenge-id, creator: tx-sender})
    (ok challenge-id)
  )
)

;; Join reading challenge
(define-public (join-challenge (challenge-id uint))
  (let (
    (challenge (unwrap! (map-get? reading-challenges challenge-id) err-not-found))
  )
    (asserts! (get active challenge) err-invalid-input)
    (asserts! (not (is-eq tx-sender (get creator challenge))) err-unauthorized)
    (asserts! (is-none (map-get? challenge-participation {challenge-id: challenge-id, participant: tx-sender})) err-already-exists)
    
    (map-set challenge-participation {challenge-id: challenge-id, participant: tx-sender} {
      books-completed: u0,
      join-date: stacks-block-height,
      completed: false
    })
    
    ;; Update challenge participants
    (map-set reading-challenges challenge-id
      (merge challenge {participants: (+ (get participants challenge) u1)})
    )
    
    (print {action: "challenge-joined", challenge-id: challenge-id, participant: tx-sender})
    (ok true)
  )
)

;; Complete reading challenge
(define-public (complete-challenge (challenge-id uint))
  (let (
    (challenge (unwrap! (map-get? reading-challenges challenge-id) err-not-found))
    (participation (unwrap! (map-get? challenge-participation {challenge-id: challenge-id, participant: tx-sender}) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (>= (get books-completed participation) (get target-books challenge)) err-unauthorized)
    (asserts! (not (get completed participation)) err-already-exists)
    
    ;; Mark challenge as completed
    (map-set challenge-participation {challenge-id: challenge-id, participant: tx-sender}
      (merge participation {completed: true})
    )
    
    ;; Update profile
    (map-set reader-profiles tx-sender
      (merge profile {challenges-completed: (+ (get challenges-completed profile) u1)})
    )
    
    ;; Award challenge completion tokens
    (try! (mint-tokens tx-sender reward-challenge))
    
    (print {action: "challenge-completed", challenge-id: challenge-id, participant: tx-sender})
    (ok true)
  )
)

;; Claim reading milestone
(define-public (claim-milestone (milestone (string-ascii 16)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (is-none (map-get? reading-milestones {reader: tx-sender, milestone: milestone})) err-already-exists)
    
    ;; Check milestone requirements
    (let (
      (milestone-met
        (if (is-eq milestone "reader-10") (>= (get books-read profile) u10)
        (if (is-eq milestone "reviewer-25") (>= (get reviews-written profile) u25)
        (if (is-eq milestone "challenger-5") (>= (get challenges-completed profile) u5)
        false))))
    )
      (asserts! milestone-met err-unauthorized)
      
      ;; Record milestone
      (map-set reading-milestones {reader: tx-sender, milestone: milestone} {
        achievement-date: stacks-block-height,
        books-count: (get books-read profile)
      })
      
      ;; Award milestone tokens
      (try! (mint-tokens tx-sender reward-milestone))
      
      (print {action: "milestone-claimed", reader: tx-sender, milestone: milestone})
      (ok true)
    )
  )
)

;; Update username
(define-public (update-username (new-username (string-ascii 32)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-username) u0) err-invalid-input)
    (map-set reader-profiles tx-sender (merge profile {username: new-username}))
    (print {action: "username-updated", reader: tx-sender})
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-reader-profile (reader principal))
  (map-get? reader-profiles reader)
)

(define-read-only (get-book (book-id uint))
  (map-get? book-registry book-id)
)

(define-read-only (get-review (book-id uint) (reviewer principal))
  (map-get? book-reviews {book-id: book-id, reviewer: reviewer})
)

(define-read-only (get-reading-progress (book-id uint) (reader principal))
  (map-get? reading-progress {book-id: book-id, reader: reader})
)

(define-read-only (get-challenge (challenge-id uint))
  (map-get? reading-challenges challenge-id)
)

(define-read-only (get-milestone (reader principal) (milestone (string-ascii 16)))
  (map-get? reading-milestones {reader: reader, milestone: milestone})
)

;; Admin functions
(define-public (verify-book (book-id uint))
  (let (
    (book (unwrap! (map-get? book-registry book-id) err-not-found))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set book-registry book-id (merge book {verified: true}))
    (print {action: "book-verified", book-id: book-id})
    (ok true)
  )
)