(set-logic ALL)
(define-fun rounding () RoundingMode RNE)

(declare-fun e1 () (_ BitVec 64))
(declare-fun e2 () (_ BitVec 64))

(define-fun fpZero () (_ FloatingPoint 11 53) (_ +zero 11 53))
(define-fun one () (_ FloatingPoint 11 53) (fp #b0 #b01111111111 #b0000000000000000000000000000000000000000000000000000))

(define-fun intE1GTintE2 () Bool (bvsgt e1 e2))
(define-fun sigmaSBV () (_ FloatingPoint 11 53) ((_ to_fp 11 53) rounding (ite intE1GTintE2 (bvsub e1 e2) (bvsub e2 e1))))

; restrict e1 and e2 to signed 31-bit range [-2^30, 2^30-1]
; so their difference fits in 32 bits and cannot overflow 64-bit arithmetic
(define-fun in31BitRange ((x (_ BitVec 64))) Bool
  (= x ((_ sign_extend 33) ((_ extract 30 0) x))))
(assert (in31BitRange e1))
(assert (in31BitRange e2))

(define-fun dist_sbv_eq () (_ FloatingPoint 11 53) sigmaSBV)
(define-fun dist_sbv_neq () (_ FloatingPoint 11 53) (ite (fp.eq dist_sbv_eq fpZero) one fpZero))


(define-fun dist_sbv_lt () (_ FloatingPoint 11 53) (ite (bvslt e1 e2) fpZero (fp.add RNE dist_sbv_eq one)))
(define-fun dist_sbv_leq () (_ FloatingPoint 11 53) (ite (bvsle e1 e2) fpZero dist_sbv_eq))
(define-fun dist_sbv_gt () (_ FloatingPoint 11 53) (ite (bvsgt e1 e2) fpZero (fp.add RNE dist_sbv_eq one)))
(define-fun dist_sbv_geq () (_ FloatingPoint 11 53) (ite (bvsge e1 e2) fpZero dist_sbv_eq))

(push 1)
(assert (fp.lt sigmaSBV fpZero))
(check-sat)
(get-model)
(get-value (sigmaSBV))
(get-value (((_ to_fp 8 24) rounding e2)))
(get-value (((_ to_fp 8 24) rounding e1)))
(get-value (intE1GTintE2))
(get-value ((bvsub e2 e1)))
(pop 1)

; dist_sbv_eq_1
; equal and not zero
(push 1)
(assert (= e1 e2))
(assert (fp.gt dist_sbv_eq fpZero))
(check-sat)
(pop 1)

; dist_sbv_eq_2
; equal and not zero
(push 1)
(assert (not (= e1 e2)))
(assert (fp.eq dist_sbv_eq fpZero))
(check-sat)
(pop 1)

; dist_sbv_neq_!
; not equal and not zero
(push 1)
(assert (not (= e1 e2)))
(assert (fp.gt dist_sbv_neq fpZero))
(check-sat)
(pop 1)

; dist_sbv_neq_2
; equal and zero
(push 1)
(assert (= e1 e2))
(assert (fp.eq dist_sbv_neq fpZero))
(check-sat)
(pop 1)

; dist_sbv_lt_1
; lt and not zero
(push 1)
(assert (bvslt e1 e2))
(assert (fp.gt dist_sbv_lt fpZero))
(check-sat)
(pop 1)

; dist_sbv_lt_2
; not lt but zero
(push 1)
(assert (not (bvslt e1 e2)))
(assert (fp.eq dist_sbv_lt fpZero))
(check-sat)
(pop 1)

; dist_sbv_leq_1
; leq and not zero
(push 1)
(assert (bvsle e1 e2))
(assert (fp.gt dist_sbv_leq fpZero))
(check-sat)
(pop 1)

; dist_sbv_leq_2
; not leq but zero
(push 1)
(assert (not (bvsle e1 e2)))
(assert (fp.eq dist_sbv_leq fpZero))
(check-sat)
(pop 1)


; dist_sbv_gt_1
; gt and not zero
(push 1)
(assert (bvsgt e1 e2))
(assert (fp.gt dist_sbv_gt fpZero))
(check-sat)
(pop 1)

; dist_sbv_gt_2
; not gt but zero
(push 1)
(assert (not (bvsgt e1 e2)))
(assert (fp.eq dist_sbv_gt fpZero))
(check-sat)
(pop 1)

; dist_sbv_geq_1
; geq and not zero
(push 1)
(assert (bvsge e1 e2))
(assert (fp.gt dist_sbv_geq fpZero))
(check-sat)
(pop 1)

; dist_sbv_geq_2
; not geq but zero
(push 1)
(assert (not (bvsge e1 e2)))
(assert (fp.eq dist_sbv_geq fpZero))
(check-sat)
(pop 1)

(exit)