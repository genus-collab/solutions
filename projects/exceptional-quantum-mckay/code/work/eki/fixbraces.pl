#!/usr/bin/perl -pi
# 1. positional defaults DD="${N:-'{...}'}" -> DEF_DD='{...}'; ... DD="${N:-$DEF_DD}"
if (/DD="\$\{(\d):-'(\{[0-9,]+\})'\}"/) {
    my ($n, $v) = ($1, $2);
    s/DD="\$\{\d:-'\{[0-9,]+\}'\}"/DD="\${$n:-\$DEF_DD}"/;
    $_ = "DEF_DD='$v'   # (a default with braces must not be written inside \${...:-...}: bash ends the expansion at the first \"}\")\n" . $_;
}
# 2. the guard: the regex in a variable (a literal "{" at the start of an unquoted =~ pattern is not portable)
s/^\[\[ "\$DD" =~ \^\{\[0-9, -\]\+\}\$ \]\] \|\| \{ (.*)$/DD_RE='^[{][-0-9, ]+[}]\$'; [[ "\$DD" =~ \$DD_RE ]] || { $1/;
