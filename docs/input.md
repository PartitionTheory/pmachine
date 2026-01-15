Update pmachine input specification with canonical bounded‑tape notation.

- Adopt |n|n|…| as the formal mathematical representation
- Add leading‑zero normalisation rule for digit‑blocks
- Add zero‑block elimination rule (discard zero blocks unless sole block)
- Update BNF grammar to reflect canonical form and semantic rules
- Clarify separator rules, validity rules, and structural invariants
- Align all documentation with the finite‑tape model used in teaching

1. Canonical Notation
A pmachine input is always represented in the bounded‑tape form:

Code
|n₁|n₂|…|nₖ|
Properties:

the tape has a left and right boundary

cardinality = number of interior blocks

each block is a digit‑block

canonical separator is always |

no empty blocks

This is the only notation used in examples, documentation, and teaching.

2. Digit‑Blocks
A digit‑block is a finite sequence of digits:

Code
0 1 2 3 4 5 6 7 8 9
Examples:

Code
|12|7|3|
|5|
|30|4|9|
3. Leading‑Zero Normalisation
Each block undergoes leading‑zero removal:

remove all leading zeros

if the block becomes empty → replace with "0"

Examples:

Code
|00030| → |30|
|07| → |7|
|0| → |0|
This ensures each block is in its simplest numeric form.

4. Zero‑Block Elimination
After leading‑zero normalisation:

any block equal to "0" is discarded,

unless it is the only block,

but a tape consisting only of "0" is invalid.

Examples:

Code
|0|0|000|5| → |5|
|000|       → invalid
|0|0|       → invalid
Zero blocks carry no structural information and cannot represent standalone objects.

5. Fundamental Unit
The smallest valid pmachine object is:

Code
|1|
There is no such thing as a |0| tape.

This is the foundational unit of the pmachine universe.

6. Separator Rules
canonical separator is |

canonical form always begins and ends with |

no empty blocks

no repeated separators

no mixed separators in user input

User input may use ., space, ,, or ;,
but canonical form always uses |.

7. Validity Rule
Any two successive non‑digit symbols that are not equal → invalid input.

Examples of invalid user input:

Code
2..3
2.;3
2 , 3
8. Cardinality
The cardinality of a pmachine object is the number of non‑zero blocks after normalisation.

Examples:

Code
|0|1|0|2|0| → |1|2|   cardinality = 2
|30|4|9|     cardinality = 3
|1|          cardinality = 1
9. BNF Grammar (Canonical Form)
Code
<INPUT>          ::= <SEP> <BLOCK> (<SEP> <BLOCK>)* <SEP>

<BLOCK>          ::= <DIGIT> <DIGIT>*
                     ; semantic rule 1: remove leading zeros
                     ; semantic rule 2: if block = "0", discard unless it is the only block
                     ; semantic rule 3: a tape consisting only of "0" is invalid

<SEP>            ::= "|"

<DIGIT>          ::= "0" | "1" | "2" | "3" | "4" | "5" | "6" | "7" | "8" | "9"
BNF defines the syntactic structure;
semantic rules enforce canonicality and purity.

10. Examples
Valid → Canonical
Code
|00030|        → |30|
|0|1|0|2|0|    → |1|2|
|5|000|7|      → |5|7|
Invalid
Code
|0|0|
|000|
||
|1||2|