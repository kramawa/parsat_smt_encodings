(set-logic ALL)
(define-fun rounding () RoundingMode RNE)

(declare-fun e1 () (_ BitVec 64))
(declare-fun e2 () (_ BitVec 64))

(define-fun fpZero () (_ FloatingPoint 11 53) (_ +zero 11 53))
(define-fun one () (_ FloatingPoint 11 53) (fp #b0 #b01111111111 #b0000000000000000000000000000000000000000000000000000))

(define-fun uintE1GTuintE2 () Bool (bvugt e1 e2))

(define-fun sigmaUBV () (_ FloatingPoint 11 53) ((_ to_fp_unsigned 11 53) rounding (ite uintE1GTuintE2 (bvsub e1 e2) (bvsub e2 e1))))

(define-fun dist_ubv_eq () (_ FloatingPoint 11 53) sigmaUBV)
(define-fun dist_ubv_neq () (_ FloatingPoint 11 53) (ite (fp.eq dist_ubv_eq fpZero) one fpZero))


(define-fun dist_ubv_lt () (_ FloatingPoint 11 53) (ite (bvult e1 e2) fpZero (fp.add RNE dist_ubv_eq one)))
(define-fun dist_ubv_leq () (_ FloatingPoint 11 53) (ite (bvule e1 e2) fpZero dist_ubv_eq))
(define-fun dist_ubv_gt () (_ FloatingPoint 11 53) (ite (bvugt e1 e2) fpZero (fp.add RNE dist_ubv_eq one)))
(define-fun dist_ubv_geq () (_ FloatingPoint 11 53) (ite (bvuge e1 e2) fpZero dist_ubv_eq))

(push 1)
(assert (fp.lt sigmaUBV fpZero))
(check-sat)
(pop 1)

; dist_ubv_eq_1
; equal and not zero
(push 1)
(assert (= e1 e2))
(assert (fp.gt dist_ubv_eq fpZero))
(check-sat)
(pop 1)

; dist_ubv_eq_2
; equal and not zero
(push 1)
(assert (not (= e1 e2)))
(assert (fp.eq dist_ubv_eq fpZero))
(check-sat)
(pop 1)

; dist_ubv_neq_!
; not equal and not zero
(push 1)
(assert (not (= e1 e2)))
(assert (fp.gt dist_ubv_neq fpZero))
(check-sat)
(pop 1)

; dist_ubv_neq_2
; equal and zero
(push 1)
(assert (= e1 e2))
(assert (fp.eq dist_ubv_neq fpZero))
(check-sat)
(pop 1)

; dist_ubv_lt_1
; lt and not zero
(push 1)
(assert (bvult e1 e2))
(assert (fp.gt dist_ubv_lt fpZero))
(check-sat)
(pop 1)

; dist_ubv_lt_2
; not lt but zero
(push 1)
(assert (not (bvult e1 e2)))
(assert (fp.eq dist_ubv_lt fpZero))
(check-sat)
(pop 1)

; dist_ubv_leq_1
; leq and not zero
(push 1)
(assert (bvule e1 e2))
(assert (fp.gt dist_ubv_leq fpZero))
(check-sat)
(pop 1)

; dist_ubv_leq_2
; not leq but zero
(push 1)
(assert (not (bvule e1 e2)))
(assert (fp.eq dist_ubv_leq fpZero))
(check-sat)
(pop 1)


; dist_ubv_gt_1
; gt and not zero
(push 1)
(assert (bvugt e1 e2))
(assert (fp.gt dist_ubv_gt fpZero))
(check-sat)
(pop 1)

; dist_ubv_gt_2
; not gt but zero
(push 1)
(assert (not (bvugt e1 e2)))
(assert (fp.eq dist_ubv_gt fpZero))
(check-sat)
(pop 1)

; dist_ubv_geq_1
; geq and not zero
(push 1)
(assert (bvuge e1 e2))
(assert (fp.gt dist_ubv_geq fpZero))
(check-sat)
(pop 1)

; dist_ubv_geq_2
; not geq but zero
(push 1)
(assert (not (bvuge e1 e2)))
(assert (fp.eq dist_ubv_geq fpZero))
(check-sat)
(pop 1)

(exit)