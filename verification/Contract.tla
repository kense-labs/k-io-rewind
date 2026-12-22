---- MODULE Contract ----
\* sync: 8e53761db1463c52e1a2b65478d757f7c1756059
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@8e53761
\* anchor accepted: verification/model.k:5@8e53761
\* anchor post: verification/model.k:5@8e53761
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,8,9,14,15,20,21,26,27,32,33,38,44,45,50,51,52,56,57,58,62,63,64,68,69,70,74,80,81,86,87,88,92,93,94,95,98,99,100,101,104,105,106,107,112,113,114,115,116}
Observed == {2,8,9,14,15,20,21,26,27,32,33,38,44,45,50,51,52,56,57,58,62,63,64,68,69,70,74,80,81,86,87,88,92,93,94,95,98,99,100,101,104,105,106,107,112,113,114,115,116}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,116}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@8e53761
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
