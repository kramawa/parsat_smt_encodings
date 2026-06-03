(define-fun rounding () RoundingMode RNE)

(declare-fun e1 () (_ FloatingPoint 11 53))
(declare-fun e2 () (_ FloatingPoint 11 53))


(define-fun dist_or_res () (_ FloatingPoint 11 53) (fp.mul rounding e1 e2))

; constant one
(define-fun one () (_ FloatingPoint 11 53) (fp #b0 #b01111111111 #b0000000000000000000000000000000000000000000000000000))

(define-fun e1NormalZero () Bool (or (fp.isNormal e1) (fp.isZero e1)))
(define-fun e2NormalZero () Bool (or (fp.isNormal e2) (fp.isZero e2)))

(assert(and e1NormalZero e2NormalZero))
(assert (fp.geq e1 (_ +zero 11 53)))
(assert (fp.geq e2 (_ +zero 11 53)))

(define-fun e1F () Bool (fp.geq e1 one))
(define-fun e2F () Bool (fp.geq e2 one))

(define-fun e1T () Bool (fp.eq e1 (_ +zero 11 53)))
(define-fun e2T () Bool (fp.eq e2 (_ +zero 11 53)))

(define-fun dist_or_res_T () Bool (fp.eq dist_or_res (_ +zero 11 53)))
(define-fun dist_or_res_F () Bool (fp.gt dist_or_res (_ +zero 11 53)))

(define-fun e1Fe2F () Bool (and e1F e2F))
(define-fun e1Fe2T () Bool (and e1F e2T))
(define-fun e1Te2F () Bool (and e1T e2F))
(define-fun e1Te2T () Bool (and e1T e2T))


(push 1)
(assert (and e1Fe2F (not dist_or_res_F)))
(check-sat)
(get-model)
(get-value (dist_or_res))
(pop 1)

(push 1)
(assert (and e1Fe2T (not dist_or_res_T)))
(check-sat)
(get-model)
(pop 1)

(push 1)
(assert (and e1Te2F (not dist_or_res_T)))
(check-sat)
(get-model)
(pop 1)

(push 1)
(assert (and e1Te2T (not dist_or_res_T)))
(check-sat)
(get-model)
(pop 1)

(exit)