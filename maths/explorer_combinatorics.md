1. Basic setup and notation
   Let
   𝑁
   =
   {
   1
   ,
   2
   ,
   3
   ,
   …
 
}
   denote the positive integers.

An input sequence is a finite ordered tuple

𝑎
=
(
𝑎
1
,
…
,
𝑎
𝑛
)
,
𝑎
𝑖
∈
𝑁
.
We will often write this in dotted form as
𝑎
1
.
𝑎
2
.
…
 
.
𝑎
𝑛
to match the original Explorer notation.

Define the length of a sequence
𝑠
=
(
𝑠
1
,
…
,
𝑠
𝑘
)
by

ℓ
(
𝑠
)
=
𝑘
.
Let
𝑆
denote the set of all finite sequences of positive integers.

2. The merge operation
   We model Explorer’s combinatorics via a local binary operation on adjacent entries.

2.1. Admissible merges
Let
𝑠
=
(
𝑠
1
,
…
,
𝑠
𝑘
)
∈
𝑆
, with
𝑘
≥
2
, and let
1
≤
𝑖
<
𝑘
.

Define the adjacent merge at position
𝑖
to be the sequence

𝑀
𝑖
(
𝑠
)
=
(
𝑠
1
,
…
,
𝑠
𝑖
−
1
,
  
𝑠
𝑖
𝑠
𝑖
+
1
,
  
𝑠
𝑖
+
2
,
…
,
𝑠
𝑘
)
.
Not every such merge is allowed in Explorer‑V1. The system imposes an empirical admissibility constraint, which we formalize as follows.

2.2. Value universe
Given an input sequence
𝑎
=
(
𝑎
1
,
…
,
𝑎
𝑛
)
, define its value universe
𝑉
(
𝑎
)
⊂
𝑁
as the set of all integer values that can appear in any Explorer state generated from
𝑎
.

Formally,
𝑉
(
𝑎
)
is defined implicitly by the state universe (next section); empirically, for all inputs tested, it satisfies:

Contains inputs:

{
𝑎
1
,
…
,
𝑎
𝑛
}
⊆
𝑉
(
𝑎
)
.
Contains all observed merge products:
whenever
𝑠
∈
𝑈
(
𝑎
)
and a merge
𝑀
𝑖
(
𝑠
)
is admissible, we have

𝑠
𝑖
𝑠
𝑖
+
1
∈
𝑉
(
𝑎
)
.
In practice,
𝑉
(
𝑎
)
can be read off from the implementation as

𝑉
(
𝑎
)
=
{
 
𝑥
∈
𝑁
:
𝑥
 appears in some 
𝑠
∈
𝑈
(
𝑎
)
 
}
.
2.3. Admissibility predicate
We now encode “which merges Explorer‑V1 actually performs”.

For a given input
𝑎
, an adjacent pair
(
𝑠
𝑖
,
𝑠
𝑖
+
1
)
in state
𝑠
is admissibly mergeable if and only if:

MergeAllowed
𝑎
(
𝑠
,
𝑖
)
⟺
𝑠
𝑖
𝑠
𝑖
+
1
∈
𝑉
(
𝑎
)
,
with the understanding that this condition is determined empirically from Explorer‑V1’s behaviour. In particular, for all tested inputs, we observe:

For
𝑎
=
(
2
,
2
)
, the merge
2
×
2
=
4
is not allowed, so the state universe is
{
(
2
,
2
)
}
.

For
𝑎
=
(
3
,
3
,
3
)
, the merges
3
×
3
=
9
are allowed at the left and right positions, yielding the states
(
3
,
3
,
3
)
,
(
3
,
9
)
,
(
9
,
3
)
.

We explicitly leave the full number‑theoretic characterization of
𝑉
(
𝑎
)
and
MergeAllowed
𝑎
as an open structural question; the definitions below capture the behavioural rules that are now matched by Explorer‑V2.

3. State universe (combinatorial object)
   Given an input sequence
   𝑎
   =
   (
   𝑎
   1
   ,
   …
   ,
   𝑎
   𝑛
   )
   , define its Explorer state universe
   𝑈
   (
   𝑎
   )
   ⊂
   𝑆
   as the smallest set of sequences satisfying:

Contains the input:

𝑎
∈
𝑈
(
𝑎
)
.
Closed under admissible adjacent merges:

For every
𝑠
∈
𝑈
(
𝑎
)
and every index
𝑖
with
1
≤
𝑖
<
ℓ
(
𝑠
)
, if
MergeAllowed
𝑎
(
𝑠
,
𝑖
)
holds, then

𝑀
𝑖
(
𝑠
)
∈
𝑈
(
𝑎
)
.
No permutations: original-order constraint.

All sequences in
𝑈
(
𝑎
)
are generated via repeated application of admissible merges on adjacent entries only; there is no operation that reorders entries arbitrarily. Thus every
𝑠
∈
𝑈
(
𝑎
)
is obtained from
𝑎
by a sequence of merges that never permutes positions, only shortens the sequence by collapsing adjacent pairs.

Empirically,
𝑈
(
𝑎
)
matches exactly the “Tree of groupings (original order only)” displayed by Explorer‑V1, and the reconstructed Explorer‑V2 engine now produces:

𝑈
V2
(
𝑎
)
=
𝑈
V1
(
𝑎
)
for all tested inputs, including:

(
2
,
2
)
,

(
2
,
2
,
3
)
,

(
2
,
2
,
3
,
3
)
,

(
3
,
3
,
3
)
,

and other nontrivial examples.

4. Examples
   4.1. Example:
   𝑎
   =
   (
   2
   ,
   2
   )
   From Explorer‑V1 we observe:

𝑈
(
2
,
2
)
=
{
(
2
,
2
)
}
.
No merges are admissible; in particular, the would‑be merge
2
×
2
=
4
is not realized as a state.

4.2. Example:
𝑎
=
(
3
,
3
,
3
)
Explorer‑V1 displays three states:

𝑈
(
3
,
3
,
3
)
=
{
(
3
,
3
,
3
)
,
 
(
3
,
9
)
,
 
(
9
,
3
)
}
.
Here the left pair
(
3
,
3
)
and the right pair
(
3
,
3
)
are admissibly mergeable, each producing a
9
.

4.3. Example:
𝑎
=
(
2
,
2
,
3
)
Explorer‑V1 and V2 both produce the same universe of seven states:

𝑈
(
2
,
2
,
3
)
=
{
 
(
2
,
2
,
3
)
,
 
(
2
,
6
)
,
 
(
4
,
3
)
,
(
2
,
3
,
2
)
,
 
(
6
,
2
)
,
 
(
3
,
2
,
2
)
,
 
(
3
,
4
)
 
}
.
All of these are obtainable from
(
2
,
2
,
3
)
via sequences of admissible adjacent merges, without any arbitrary permutations.

4.4. Example:
𝑎
=
(
2
,
2
,
3
,
3
)
Explorer‑V1 shows 21 distinct states; Explorer‑V2 now matches this set exactly. Writing them in sorted order for comparison:

𝑈
(
2
,
2
,
3
,
3
)
=
{
 
(
2
,
2
,
3
,
3
)
,
 
(
2
,
2
,
9
)
,
 
(
2
,
3
,
2
,
3
)
,
 
(
2
,
3
,
3
,
2
)
,
 
(
2
,
3
,
6
)
,
 
(
2
,
6
,
3
)
,
 
(
2
,
9
,
2
)
,
(
3
,
2
,
2
,
3
)
,
 
(
3
,
2
,
3
,
2
)
,
 
(
3
,
2
,
6
)
,
 
(
3
,
3
,
2
,
2
)
,
 
(
3
,
3
,
4
)
,
 
(
3
,
4
,
3
)
,
 
(
3
,
6
,
2
)
,
(
4
,
3
,
3
)
,
 
(
4
,
9
)
,
 
(
6
,
2
,
3
)
,
 
(
6
,
3
,
2
)
,
 
(
6
,
6
)
,
 
(
9
,
2
,
2
)
,
 
(
9
,
4
)
 
}
.
This set is closed under the admissible merge operation in the sense of Section 3, and matches V1’s output exactly.

5. Summary of empirically established rules
   For every tested input
   𝑎
   , the Explorer‑V1 / V2 combinatorial engine satisfies:

Pairwise‑only merges:  
Only merges of adjacent pairs are ever performed; no triple or higher‑arity merges occur in a single step.

Original order preserved:  
There is no global permutation operation; all states are derived from
𝑎
by consecutive adjacent merges.

Finite state universe:  
The process terminates after finitely many merges, and
𝑈
(
𝑎
)
is finite.

Behavioural equivalence of V1 and V2:  
The reconstructed Explorer‑V2 engine now satisfies

𝑈
V2
(
𝑎
)
=
𝑈
V1
(
𝑎
)
for all inputs tested, so the state universe can be treated as an intrinsic object, independent of the implementation.

Open structural question:  
A complete intrinsic number‑theoretic characterization of the value universe
𝑉
(
𝑎
)
and the admissibility predicate
MergeAllowed
𝑎
remains to be worked out; this document records the empirically verified axioms that any such characterization must satisfy.