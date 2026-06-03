(define-fun rounding () RoundingMode RNE)

; constant one
(define-fun one () (_ FloatingPoint 11 53) (fp #b0 #b01111111111 #b0000000000000000000000000000000000000000000000000000))
; constant zero
(define-fun zero () (_ FloatingPoint 11 53) (_ +zero 11 53))

(declare-fun e1 () (_ FloatingPoint 11 53))
(declare-fun e2 () (_ FloatingPoint 11 53))

(define-fun e1F () Bool (fp.geq e1 one))
(define-fun e2F () Bool (fp.geq e2 one))

(define-fun e1T () Bool (fp.eq e1 zero))
(define-fun e2T () Bool (fp.eq e2 zero))

(define-fun dist_negE1 () (_ FloatingPoint 11 53) (ite e1T one zero))
(define-fun dist_negE2 () (_ FloatingPoint 11 53) (ite e2T one zero))

(define-fun dist_impl_res () (_ FloatingPoint 11 53) (fp.mul rounding dist_negE1 e2))

(define-fun e1NormalZero () Bool (or (fp.isNormal e1) (fp.isZero e1)))
(define-fun e2NormalZero () Bool (or (fp.isNormal e2) (fp.isZero e2)))

(assert(and e1NormalZero e2NormalZero))
(assert (fp.geq e1 zero))
(assert (fp.geq e2 zero))


(define-fun dist_impl_res_T () Bool (fp.eq dist_impl_res zero))
(define-fun dist_impl_res_F () Bool (fp.gt dist_impl_res zero))

(define-fun e1Fe2F () Bool (and e1F e2F))
(define-fun e1Fe2T () Bool (and e1F e2T))
(define-fun e1Te2F () Bool (and e1T e2F))
(define-fun e1Te2T () Bool (and e1T e2T))


(push 1)
(assert (and e1Fe2F (not dist_impl_res_T)))
(check-sat)
(get-model)
(get-value (dist_impl_res))
(pop 1)

(push 1)
(assert (and e1Fe2T (not dist_impl_res_T)))
(check-sat)
(get-model)
(get-value (dist_impl_res))
(pop 1)

(push 1)
(assert (and e1Te2F (not dist_impl_res_F)))
(check-sat)
(get-model)
(get-value (dist_impl_res))
(pop 1)

(push 1)
(assert (and e1Te2T (not dist_impl_res_T)))
(check-sat)
(get-model)
(get-value (dist_impl_res))
(pop 1)

(exit)