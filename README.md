🧭 Project Timeline & Purpose
2005 → Initial Discovery  
2026‑01‑07 12:09 GMT → First Copilot‑assisted program  
→ First GitHub commit

This repository is an honest record of a long chain of events. What began as an accidental encounter and a simple test program quickly turned into ten days of uninterrupted work. The result is the beginning of a set of tools designed to teach, explore, and visualise the pmachine, whose formal definition lives at:

👉 https://github.com/PartitionTheory

📘 README.md — The pmachine
Abstract
The pmachine is a two‑world computational structure defined over a canonical tape input of positive integers. Each block expands into a unary internal structure, and a serial computation produces a complete internal numbering from 
0
 to 
𝑐
−
1
, where 
𝑐
 is the product of the input blocks. The pmachine exhibits a dual nature:

a spatial world of expanded tape geometry,

and a numerical world derived from the clock 
𝑐
.

These two worlds are linked by a simple but powerful serial computation that assigns scale factors to each block and produces an entropically complete internal structure. A compressed N−1 form emerges naturally, resembling binary weights to observers unfamiliar with the underlying machine.

The pmachine is direction‑agnostic, mathematically elegant, and surprisingly expressive.

1. Canonical Input
A pmachine input is a finite sequence of positive integers:

∣
𝑛
1
∣
𝑛
2
∣
…
∣
𝑛
𝑘
∣
Each 
𝑛
𝑖
 is a block size.

2. The Clock
The clock is defined as:

𝑐
=
∏
𝑖
=
1
𝑘
𝑛
𝑖
The internal numerical world spans:

0
…
(
𝑐
−
1
)
3. Serial s‑Computation
The pmachine computes a scale factor 
𝑠
𝑖
 for each block using a serial division sweep.

Left → Right sweep
𝑠
1
=
𝑐
𝑛
1
,
𝑠
2
=
𝑠
1
𝑛
2
,
…
,
𝑠
𝑘
=
1
Right → Left sweep
𝑠
𝑘
=
𝑐
𝑛
𝑘
,
𝑠
𝑘
−
1
=
𝑠
𝑘
𝑛
𝑘
−
1
,
…
,
𝑠
1
=
1
Both sweeps produce valid entropically complete structures.
The only difference is which block receives 
𝑠
=
1
.

4. Pure Entropic Form
Each block 
∣
𝑛
𝑖
∣
 expands into 
𝑛
𝑖
 internal positions:

{
0
,
1
,
…
,
𝑛
𝑖
−
1
}
The pure entropic internal structure of block 
𝑖
 is:

{
0
,
1
,
…
,
𝑛
𝑖
−
1
}
⋅
𝑠
𝑖
Thus the full tape becomes:

∣
 
0
,
𝑠
𝑖
,
2
𝑠
𝑖
,
…
,
(
𝑛
𝑖
−
1
)
𝑠
𝑖
 
∣
for each block.

Invariant: f = 0
In the pure entropic form, the leftmost position of every block is always 
0
.
This is a structural invariant of the pmachine.

Invariant: Sum of rightmost l‑values
Let 
𝐿
𝑖
=
(
𝑛
𝑖
−
1
)
𝑠
𝑖
.
Then:

∑
𝑖
=
1
𝑘
𝐿
𝑖
=
𝑐
−
1
This is the entropic completeness condition.

5. Compressed N−1 Form
Define the compression map 
𝜅
 by keeping only the rightmost value of each block:

𝜅
(
∣
0
,
𝑠
𝑖
,
…
,
(
𝑛
𝑖
−
1
)
𝑠
𝑖
∣
)
=
∣
(
𝑛
𝑖
−
1
)
𝑠
𝑖
∣
The N−1 form is:

∣
𝐿
1
∣
𝐿
2
∣
…
∣
𝐿
𝑘
∣
This form resembles binary or mixed‑radix weights to observers unfamiliar with the pmachine.

6. Worked Examples
Example 1: |3|4|
Clock:

𝑐
=
12
Left→Right sweep:

𝑠
1
=
12
/
3
=
4

𝑠
2
=
4
/
4
=
1

Pure form:

Code
|0,4,8|0,1,2,3|
N−1 form:

Code
|8|3|
Check:

8
+
3
=
11
=
𝑐
−
1
Example 2: |2|2|2|
Clock:

𝑐
=
8
Left→Right sweep:

𝑠
1
=
4

𝑠
2
=
2

𝑠
3
=
1

Pure form:

Code
|0,4|0,2|0,1|
N−1 form:

Code
|4|2|1|
Check:

4
+
2
+
1
=
7
=
𝑐
−
1
Right→Left sweep produces:

Code
|0,1|0,2|0,4|
Same invariant.

7. Direction Symmetry
The pmachine is direction‑agnostic:

Left→Right and Right→Left sweeps both produce valid entropic structures.

The distribution of scale factors changes.

The entropic completeness condition remains invariant.

This symmetry hints at deeper algebraic structure.

8. Conceptual Notes
The pmachine operates in two worlds: spatial and numerical.

The pure entropic form is the maximal‑information representation.

The N−1 form is a compressed shadow that resembles binary.

The machine’s invariants emerge naturally from its construction.

The structure is simple enough to teach “in the sand,” yet rich enough for formal study.

9. Roadmap
Future additions:

λ‑calculus mapping

the “other form” of the machine

teaching methods

extended examples

potential applications in arithmetic, encoding, and computation theory