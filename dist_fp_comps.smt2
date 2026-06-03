(set-logic ALL)
(define-fun rounding () RoundingMode RNE)

(declare-fun f1 () (_ FloatingPoint 11 53))
(declare-fun f2 () (_ FloatingPoint 11 53))

(declare-fun e1 () (_ BitVec 64))
(assert (= ((_ to_fp 11 53) e1) f1))
(declare-fun e2 () (_ BitVec 64))
(assert (= ((_ to_fp 11 53) e2) f2))

(define-fun fpZero () (_ FloatingPoint 11 53) (_ +zero 11 53))
(define-fun one () (_ FloatingPoint 11 53) (fp #b0 #b01111111111 #b0000000000000000000000000000000000000000000000000000))

(define-fun uintE1GTuintE2 () Bool (bvugt e1 e2))
(define-fun sigmaUBV () (_ FloatingPoint 11 53) ((_ to_fp_unsigned 11 53) rounding (ite uintE1GTuintE2 (bvsub e1 e2) (bvsub e2 e1))))
(define-fun anyNAN () Bool (or (fp.isNaN f1) (fp.isNaN f2)))

(define-fun dist_fp_eq_0 () (_ FloatingPoint 11 53) (ite anyNAN one (ite (fp.eq f1 f2) fpZero sigmaUBV)))

(push 1)
(assert (fp.lt sigmaUBV fpZero))
(check-sat)
(get-model)
(get-value (sigmaUBV))
(pop 1)

; dist_eq0
; equal and not zero
(push 1)
(assert (fp.eq f2 f1))
(assert (not(fp.eq dist_fp_eq_0 fpZero)))
(check-sat)
(get-model)
(get-value (sigmaUBV))
(pop 1)

; dist_eq0
; equal and not zero
(push 1)
(assert (not (fp.eq f2 f1)))
(assert (fp.leq dist_fp_eq_0 fpZero))
(check-sat)
(pop 1)


(define-fun dist_neq_0 () (_ FloatingPoint 11 53) (ite (fp.eq dist_fp_eq_0 fpZero) one fpZero))


(define-fun dist_lt_0 () (_ FloatingPoint 11 53) (ite (fp.lt f1 f2) fpZero (fp.add RNE dist_fp_eq_0 one)))

; dist_lt_1
; lt and not zero
(push 1)
(assert (fp.lt f1 f2))
(assert (not(fp.eq dist_lt_0 fpZero)))
(check-sat)
(pop 1)

; dist_lt_2
; not lt but zero
(push 1)
(assert (not (fp.lt f1 f2)))
(assert (fp.leq dist_lt_0 fpZero))
(check-sat)
(pop 1)

(define-fun dist_leq_0 () (_ FloatingPoint 11 53) (ite (fp.leq f1 f2) fpZero dist_fp_eq_0))

; dist_leq_1
; leq and not zero
(push 1)
(assert (fp.leq f1 f2))
(assert (not(fp.eq dist_leq_0 fpZero)))
(check-sat)
(pop 1)

; dist_leq_2
; not leq but zero
(push 1)
(assert (not (fp.leq f1 f2)))
(assert (fp.leq dist_leq_0 fpZero))
(check-sat)
(get-model)
(get-value (sigmaUBV))
(pop 1)

(define-fun dist_gt_0 () (_ FloatingPoint 11 53) (ite (fp.gt f1 f2) fpZero (fp.add RNE dist_fp_eq_0 one)))

; dist_gt_1
; gt and not zero
(push 1)
(assert (fp.gt f1 f2))
(assert (not(fp.eq dist_gt_0 fpZero)))
(check-sat)
(pop 1)

; dist_gt_2
; not gt but zero
(push 1)
(assert (not (fp.gt f1 f2)))
(assert (fp.leq dist_gt_0 fpZero))
(check-sat)
(pop 1)


(define-fun dist_geq_0 () (_ FloatingPoint 11 53) (ite (fp.geq f1 f2) fpZero dist_fp_eq_0))

; dist_geq_1
; geq and not zero
(push 1)
(assert (fp.geq f1 f2))
(assert (not(fp.eq dist_geq_0 fpZero)))
(check-sat)
(pop 1)

; dist_geq_1
; not geq but zero
(push 1)
(assert (not (fp.geq f1 f2)))
(assert (fp.leq dist_geq_0 fpZero))
(check-sat)
(get-model)
(pop 1)


(define-fun dist_lt_1 () (_ FloatingPoint 11 53) (ite anyNAN fpZero dist_geq_0))

; dist_nlt_1
; nlt and not zero
(push 1)
(assert (not (fp.lt f1 f2)))
(assert (not(fp.eq dist_lt_1 fpZero)))
(check-sat)
(pop 1)

; dist_nlt_2
; not nlt but zero
(push 1)
(assert (fp.lt f1 f2))
(assert (fp.leq dist_lt_1 fpZero))
(check-sat)
(pop 1)

(define-fun dist_leq_1 () (_ FloatingPoint 11 53) (ite anyNAN fpZero dist_gt_0))

; dist_nleq_1
; nleq and not zero
(push 1)
(assert (not (fp.leq f1 f2)))
(assert (not(fp.eq dist_leq_1 fpZero)))
(check-sat)
(pop 1)

; dist_nleq_2
; not nleq but zero
(push 1)
(assert (fp.leq f1 f2))
(assert (fp.leq dist_leq_1 fpZero))
(check-sat)
(get-model)
(pop 1)

(define-fun dist_gt_1 () (_ FloatingPoint 11 53) (ite anyNAN fpZero dist_leq_0))

; dist_ngt_1
; ngt and not zero
(push 1)
(assert (not (fp.gt f1 f2)))
(assert (not(fp.eq dist_gt_1 fpZero)))
(check-sat)
(pop 1)

; dist_ngt_2
; not ngt but zero
(push 1)
(assert (fp.gt f1 f2))
(assert (fp.leq dist_gt_1 fpZero))
(check-sat)
(pop 1)

(define-fun dist_geq_1 () (_ FloatingPoint 11 53) (ite anyNAN fpZero dist_lt_0))

; dist_ngeq_1
; ngeq and not zero
(push 1)
(assert (not (fp.geq f1 f2)))
(assert (not(fp.eq dist_geq_1 fpZero)))
(check-sat)
(pop 1)

; dist_ngeq_2
; not ngeq but zero
(push 1)
(assert (fp.geq f1 f2))
(assert (fp.leq dist_geq_1 fpZero))
(check-sat)
(get-model)
(pop 1)

(exit)