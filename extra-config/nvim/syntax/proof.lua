-- Highlighting for plain-text Hoare logic proofs (.proof files)
if vim.b.current_syntax then
    return
end

vim.cmd [[
    syntax case match

    " Program code
    syntax keyword proofKeyword while if else
    syntax keyword proofBoolean true false
    syntax match proofNumber /\<\d\+\>/

    " Logic symbols, their plain-keyboard forms (-> <-> |- etc.), comparisons and assignment.
    " Longer forms come first so -> isn't matched as - and >
    syntax match proofOperator /<->\|<=>\|->\|=>\|_|_\||=\||-\|-|\|:=\|==\|!=\|&&\|||\|⊣⊢\|⊢\%(par\|tot\|AR\)\=\|[∀∃→←↔⇒⇔∧∨¬≡≤≥≠⊢⊣⊨⊩⟚⟛↦⊤⊥ℕ=<>~!&^]/

    " Substitutions like [i+1/i]
    syntax match proofSubst "\[[^][/]\+/[^][/]\+\]"

    " Assertions: a { at the start of a line, up to the matching }.
    " Rules and VCs are included for annotations beside a multi-line assertion
    syntax region proofAssertion start=/^\s*\zs{/ end=/}/ contains=proofOperator,proofSubst,proofBoolean,proofNumber,proofRule,proofVC

    " Proof rules, verification conditions, invariant parts and question labels
    syntax keyword proofRule Asg Impl PWhile TWhile While Cond If Comp Seq Cons Skip MT PBC LEM copy premise assumption
    " Natural deduction labels like ∧i, ∨e1, ¬¬e. Not ∀i. or ∃e. (a quantifier over i or e)
    syntax match proofRule /\%(¬¬\|[∧∨→¬⊥↔∀∃=]\)[ie][12]\=\>\.\@!/
    syntax match proofVC /\<VC\d\+\>/
    syntax match proofVC /\<I\.\d\+\>/
    syntax match proofSection /^\s*[ivx]\+)/
    syntax keyword proofStep IF ELSE Case assume

    highlight default link proofKeyword Keyword
    highlight default link proofBoolean Boolean
    highlight default link proofNumber Number
    highlight default link proofOperator Operator
    highlight default link proofSubst Special
    highlight default link proofAssertion String
    highlight default link proofRule Type
    highlight default link proofVC Function
    highlight default link proofSection Title
    highlight default link proofStep Statement
]]

vim.b.current_syntax = 'proof'
