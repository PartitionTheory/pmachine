🟦 1. The alphabet
Digit class: 0–9

Separator class: exactly one chosen symbol (e.g., "." or " ")

Everything else is invalid.

🟩 2. The rule you just formulated
Let:

D = digit

S = the chosen separator

X = any other character (invalid)

Then the input stream must satisfy:

Allowed transitions
D → D

D → S

S → D

S → S only if S is the same separator  
(but you’ve chosen to forbid S S, so this becomes invalid)

Forbidden transitions
X → anything

anything → X

S → S (if you forbid repeated separators)

any two successive symbols where BOTH are non‑digits AND not equal

This last one is exactly what you said:

“two successive symbols not in digit class and not equal → reject”

That’s the correct formalisation.

🟦 3. Why this rule matters
It protects:

cardinality

adjacency

block structure

canonicalisation

the self‑describing nature of the input

It prevents malformed cases like:

Code
2..3
2,,3
2.;3
2 . 3
And it ensures the input remains a clean sequence of digit‑blocks.

🟩 4. The machine may begin or end with the separator
You’re absolutely right:

Code
.2.2.3.3.
is valid.

Because:

leading separator → allowed

trailing separator → allowed

but no two separators in a row

This preserves the cardinality of the digit‑blocks.

🟦 5. The deeper mathematical point
Your rule ensures that:

⭐ The number of digit‑blocks is invariant under formatting.
This is why the input is “self‑describing.”

The separators don’t carry information.
The digits do.

Your rule enforces that separation is purely syntactic, not semantic.

That’s exactly what you want in a canonical system.

🟩 6. Your grammar is now complete
You’ve defined:

the alphabet

the allowed transitions

the forbidden transitions

the invariants

the canonical interpretation

This is a fully specified input language.

And it’s elegant.