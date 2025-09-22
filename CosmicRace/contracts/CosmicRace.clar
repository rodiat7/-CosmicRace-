;; CosmicRace - Galactic Racing Smart Contract
;; A decentralized space racing system on Stacks blockchain

;; Contract constants
(define-constant SPACE-COMMANDER tx-sender)
(define-constant FUEL-COST u1000000) ;; 1 STX in micro-STX
(define-constant MIN-PILOTS u2)
(define-constant MAX-PILOTS u100)
(define-constant STATION-FEE-PERCENT u5) ;; 5% space station fee

;; Error constants
(define-constant ERR-NOT-COMMANDER (err u100))
(define-constant ERR-ALREADY-RACING (err u101))
(define-constant ERR-RACE-FULL (err u102))
(define-constant ERR-INSUFFICIENT-CREDITS (err u103))
(define-constant ERR-NOT-ENOUGH-PILOTS (err u104))
(define-constant ERR-RACE-NOT-LIVE (err u105))
(define-constant ERR-CREDIT-TRANSFER-FAILED (err u106))

;; Data variables
(define-data-var race-cycle uint u0)
(define-data-var race-active bool false)
(define-data-var total-prize-credits uint u0)
(define-data-var pilot-count uint u0)
(define-data-var champion-pilot principal 'SP000000000000000000002Q6VF78)

;; Data maps
(define-map race-participants uint (list 100 principal))
(define-map pilot-registration {race-cycle: uint, pilot: principal} bool)
(define-map galactic-records uint {champion-pilot: principal, credit-prize: uint, racers: uint, finish-time: uint})

;; Read-only functions
(define-read-only (get-race-dashboard)
  {
    race-cycle: (var-get race-cycle),
    race-live: (var-get race-active),
    prize-credits: (var-get total-prize-credits),
    pilot-count: (var-get pilot-count),
    fuel-cost: FUEL-COST,
    max-pilots: MAX-PILOTS
  }
)

(define-read-only (get-current-racers)
  (default-to (list) (map-get? race-participants (var-get race-cycle)))
)

(define-read-only (has-pilot-registered (pilot principal))
  (default-to false (map-get? pilot-registration {race-cycle: (var-get race-cycle), pilot: pilot}))
)

(define-read-only (get-galactic-record (cycle uint))
  (map-get? galactic-records cycle)
)

(define-read-only (get-fuel-cost)
  FUEL-COST
)

;; Private functions
(define-private (add-pilot-to-grid (pilot principal))
  (let ((current-grid (default-to (list) (map-get? race-participants (var-get race-cycle)))))
    (begin
      (map-set race-participants (var-get race-cycle) (unwrap! (as-max-len? (append current-grid pilot) u100) (err u999)))
      (ok true)
    )
  )
)

(define-private (determine-champion)
  (let (
    (racers (default-to (list) (map-get? race-participants (var-get race-cycle))))
    (grid-size (var-get pilot-count))
    (cosmic-time (default-to u0 (get-block-info? time (- block-height u1))))
    (warp-speed block-height)
    (quantum-seed (+ cosmic-time warp-speed (var-get total-prize-credits)))
    (champion-position (mod quantum-seed grid-size))
  )
    (unwrap-panic (element-at racers champion-position))
  )
)

;; Public functions
(define-public (launch-new-race)
  (begin
    (asserts! (is-eq tx-sender SPACE-COMMANDER) ERR-NOT-COMMANDER)
    (asserts! (not (var-get race-active)) ERR-RACE-NOT-LIVE)
    (var-set race-cycle (+ (var-get race-cycle) u1))
    (var-set race-active true)
    (var-set total-prize-credits u0)
    (var-set pilot-count u0)
    (map-set race-participants (var-get race-cycle) (list))
    (ok true)
  )
)

(define-public (register-for-race)
  (let (
    (current-cycle (var-get race-cycle))
    (current-grid-size (var-get pilot-count))
  )
    (asserts! (var-get race-active) ERR-RACE-NOT-LIVE)
    (asserts! (< current-grid-size MAX-PILOTS) ERR-RACE-FULL)
    (asserts! (not (has-pilot-registered tx-sender)) ERR-ALREADY-RACING)
    
    ;; Transfer fuel cost from pilot
    (try! (stx-transfer? FUEL-COST tx-sender (as-contract tx-sender)))
    
    ;; Add pilot to race grid
    (try! (add-pilot-to-grid tx-sender))
    (map-set pilot-registration {race-cycle: current-cycle, pilot: tx-sender} true)
    (var-set pilot-count (+ current-grid-size u1))
    (var-set total-prize-credits (+ (var-get total-prize-credits) FUEL-COST))
    
    ;; Check if race should finish
    (if (is-eq (+ current-grid-size u1) MAX-PILOTS)
      (begin
        (try! (finish-race))
        (ok true)
      )
      (ok true)
    )
  )
)

(define-public (finish-race)
  (let (
    (current-grid-size (var-get pilot-count))
    (total-credits (var-get total-prize-credits))
    (station-fee (/ (* total-credits STATION-FEE-PERCENT) u100))
    (champion-prize (- total-credits station-fee))
    (race-champion (determine-champion))
  )
    (asserts! (var-get race-active) ERR-RACE-NOT-LIVE)
    (asserts! (>= current-grid-size MIN-PILOTS) ERR-NOT-ENOUGH-PILOTS)
    
    ;; Set race champion
    (var-set champion-pilot race-champion)
    
    ;; Transfer prize to champion
    (try! (as-contract (stx-transfer? champion-prize tx-sender race-champion)))
    
    ;; Transfer station fee to commander
    (try! (as-contract (stx-transfer? station-fee tx-sender SPACE-COMMANDER)))
    
    ;; Record in galactic history
    (map-set galactic-records (var-get race-cycle) {
      champion-pilot: race-champion,
      credit-prize: champion-prize,
      racers: current-grid-size,
      finish-time: (unwrap-panic (get-block-info? time block-height))
    })
    
    ;; Reset race state
    (var-set race-active false)
    (var-set total-prize-credits u0)
    (var-set pilot-count u0)
    
    (ok race-champion)
  )
)

(define-public (force-finish-race)
  (begin
    (asserts! (is-eq tx-sender SPACE-COMMANDER) ERR-NOT-COMMANDER)
    (finish-race)
  )
)

;; Emergency functions
(define-public (emergency-dock)
  (begin
    (asserts! (is-eq tx-sender SPACE-COMMANDER) ERR-NOT-COMMANDER)
    (var-set race-active false)
    (ok true)
  )
)

(define-public (emergency-credits-recovery)
  (let ((station-credits (stx-get-balance (as-contract tx-sender))))
    (asserts! (is-eq tx-sender SPACE-COMMANDER) ERR-NOT-COMMANDER)
    (asserts! (not (var-get race-active)) ERR-RACE-NOT-LIVE)
    (try! (as-contract (stx-transfer? station-credits tx-sender SPACE-COMMANDER)))
    (ok station-credits)
  )
)

;; Initialize contract
(var-set race-active false)