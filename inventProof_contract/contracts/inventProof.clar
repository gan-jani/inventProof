;; title: inventProof
;; version: 1.0.0
;; summary: Logs cryptographically secured hashes of invention disclosure documents on-chain
;; description: This contract allows inventors to establish irrefutable prior art for future patent filings
;;              by recording document hashes with timestamps on the Stacks blockchain.

;; constants
(define-constant ERR_ALREADY_REGISTERED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_UNAUTHORIZED (err u102))
(define-constant ERR_INVALID_HASH (err u103))

(define-constant CONTRACT_OWNER tx-sender)

;; data maps
;; Map to store invention proofs: hash -> proof details
(define-map invention-proofs
  (buff 32) ;; SHA-256 hash of the invention disclosure document
  {
    inventor: principal,
    timestamp: uint,
    block-height: uint,
    title: (string-ascii 256),
    metadata-uri: (optional (string-ascii 256))
  }
)

;; Map to track inventions by inventor for easy lookup
(define-map inventor-proofs
  { inventor: principal, proof-id: uint }
  (buff 32)
)

;; data vars
;; Counter for tracking total number of proofs registered
(define-data-var total-proofs uint u0)

;; Counter per inventor
(define-map inventor-proof-count principal uint)

;; public functions

;; Register a new invention proof
;; @param document-hash: SHA-256 hash of the invention disclosure document
;; @param title: Short title/description of the invention
;; @param metadata-uri: Optional URI pointing to additional metadata (IPFS, etc.)
;; @returns: The document hash on success
(define-public (register-invention (document-hash (buff 32))
                                   (title (string-ascii 256))
                                   (metadata-uri (optional (string-ascii 256))))
  (let
    (
      (current-count (default-to u0 (map-get? inventor-proof-count tx-sender)))
      (proof-exists (map-get? invention-proofs document-hash))
    )
    ;; Check if hash already registered
    (asserts! (is-none proof-exists) ERR_ALREADY_REGISTERED)

    ;; Check hash is not empty (all zeros)
    (asserts! (not (is-eq document-hash 0x0000000000000000000000000000000000000000000000000000000000000000)) ERR_INVALID_HASH)

    ;; Store the proof
    (map-set invention-proofs
      document-hash
      {
        inventor: tx-sender,
        timestamp: burn-block-height,
        block-height: stacks-block-height,
        title: title,
        metadata-uri: metadata-uri
      }
    )

    ;; Update inventor's proof tracking
    (map-set inventor-proofs
      { inventor: tx-sender, proof-id: current-count }
      document-hash
    )

    ;; Update counters
    (map-set inventor-proof-count tx-sender (+ current-count u1))
    (var-set total-proofs (+ (var-get total-proofs) u1))

    (ok document-hash)
  )
)

;; Update metadata URI for an existing proof (only by original inventor)
;; @param document-hash: The hash of the registered invention
;; @param new-metadata-uri: New metadata URI
;; @returns: Success indicator
(define-public (update-metadata-uri (document-hash (buff 32))
                                    (new-metadata-uri (string-ascii 256)))
  (let
    (
      (proof (unwrap! (map-get? invention-proofs document-hash) ERR_NOT_FOUND))
    )
    ;; Only original inventor can update
    (asserts! (is-eq tx-sender (get inventor proof)) ERR_UNAUTHORIZED)

    ;; Update the proof with new metadata URI
    (map-set invention-proofs
      document-hash
      (merge proof { metadata-uri: (some new-metadata-uri) })
    )

    (ok true)
  )
)

;; read only functions

;; Get proof details by document hash
;; @param document-hash: The hash to lookup
;; @returns: Proof details if found
(define-read-only (get-proof (document-hash (buff 32)))
  (map-get? invention-proofs document-hash)
)

;; Verify if a document hash is registered
;; @param document-hash: The hash to verify
;; @returns: true if registered, false otherwise
(define-read-only (is-registered (document-hash (buff 32)))
  (is-some (map-get? invention-proofs document-hash))
)

;; Get proof by inventor and their proof index
;; @param inventor: The inventor's principal
;; @param proof-id: The index of the proof for this inventor
;; @returns: The document hash if found
(define-read-only (get-inventor-proof (inventor principal) (proof-id uint))
  (map-get? inventor-proofs { inventor: inventor, proof-id: proof-id })
)

;; Get total number of proofs registered by an inventor
;; @param inventor: The inventor's principal
;; @returns: Number of proofs registered
(define-read-only (get-inventor-proof-count (inventor principal))
  (default-to u0 (map-get? inventor-proof-count inventor))
)

;; Get total number of proofs in the system
;; @returns: Total proof count
(define-read-only (get-total-proofs)
  (var-get total-proofs)
)

;; Verify proof ownership
;; @param document-hash: The hash to check
;; @param claimed-inventor: The principal claiming to be the inventor
;; @returns: true if the claimed-inventor is the actual inventor
(define-read-only (verify-inventor (document-hash (buff 32)) (claimed-inventor principal))
  (match (map-get? invention-proofs document-hash)
    proof (is-eq (get inventor proof) claimed-inventor)
    false
  )
)

;; Get proof timestamp and block height for verification
;; @param document-hash: The hash to lookup
;; @returns: Tuple with timestamp and block-height if found
(define-read-only (get-proof-timestamp (document-hash (buff 32)))
  (match (map-get? invention-proofs document-hash)
    proof (some {
      timestamp: (get timestamp proof),
      block-height: (get block-height proof)
    })
    none
  )
)
