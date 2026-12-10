#!/usr/bin/perl
# book.pl -- drafting agent D4: a third, independent implementation (perl, exact integer/rational arithmetic) of the
# item-3 bookkeeping rules, applied to the string data of target-c (e6lr-geometry-table.m).  It
#  (1) derives the event list of each canonical string from its vertices and crossings,
#  (2) applies the passage / U-turn / hairpin / start rules, with exact transport of the root,
#  (3) sums the values per column and compares with the table typeset in sec16-07-bookkeeping.tex,
#  (4) compares event by event with agent global's log (events.txt),
#  (5) checks the tail normalisation A = <gamma_end, omega_3>/6 = +A0,
#  (6) writes the LaTeX rows of the event table (events-table2.tex; plain q, with the vertex column).
use strict; use warnings;

my $SCR = "<scratch-2>/scratchpad";
my $geo = "$SCR/route2/lr/target/data/e6lr-geometry-table.m";
my $evg = "$SCR/writeup/D4/events.txt";
my $out = "$SCR/writeup/D4/events-table2.tex";

# ---------------- E6 Cartan matrix (chain 1-2-3-4-5, node 6 on node 3) ----------------
my @C = ([2,-1,0,0,0,0],[-1,2,-1,0,0,0],[0,-1,2,-1,0,-1],[0,0,-1,2,-1,0],[0,0,0,-1,2,0],[0,0,-1,0,0,2]);
sub al { my $i = shift; my @v = (0)x6; $v[$i-1] = 1; return \@v; }
sub pr { my ($a,$b) = @_; my $s = 0; for my $i (0..5) { for my $j (0..5) { $s += $a->[$i]*$C[$i][$j]*$b->[$j]; } } return $s; }
sub refl { my ($b,$g) = @_; my $c = pr($g,$b); return [ map { $g->[$_] - $c*$b->[$_] } 0..5 ]; }
sub vstr { my $g = shift; return join(",", @$g); }
sub add { my ($g,$x,$a,$y,$b) = @_; return [ map { $g->[$_] + $x*$a->[$_] + $y*$b->[$_] } 0..5 ]; }

# ---------------- Laurent polynomials in q: hash exponent -> integer coefficient ----------------
sub lp { my %h = @_; return \%h; }
sub lpadd { my ($a,$b,$s) = @_; $s //= 1; my %h = %$a; for my $e (keys %$b) { $h{$e} = ($h{$e}//0) + $s*$b->{$e}; delete $h{$e} if $h{$e} == 0; } return \%h; }
sub lpscale { my ($a,$c,$sh) = @_; my %h; for my $e (keys %$a) { my $v = $c*$a->{$e}; $h{$e+$sh} = $v if $v != 0; } return \%h; }
sub lpstr { my $p = shift; my @e = sort { $a <=> $b } keys %$p; return "0" unless @e;
  my $s = ""; for my $e (@e) { my $c = $p->{$e}; my $t;
    my $m = ($e == 0) ? "" : "q^$e";
    if ($m eq "") { $t = "$c"; } elsif ($c == 1) { $t = $m; } elsif ($c == -1) { $t = "-$m"; } else { $t = "$c*$m"; }
    $s .= ($s eq "" ? $t : ($t =~ /^-/ ? " $t" : " +$t")); } return $s; }
sub lptex { my $p = shift; my @e = sort { $a <=> $b } keys %$p; return "0" unless @e;
  my $s = ""; for my $e (@e) { my $c = $p->{$e}; my $m = ($e == 0) ? "" : ($e == 1 ? "q" : "q^{$e}");
    my $t; if ($m eq "") { $t = "$c"; } elsif ($c == 1) { $t = $m; } elsif ($c == -1) { $t = "-$m"; } else { $t = "$c$m"; }
    $s .= ($s eq "" ? $t : ($t =~ /^-/ ? $t : "+$t")); } return $s; }

# ---------------- corners ----------------
my %ctype = (38 => "C", 39 => "A1", 40 => "A1", 41 => "A2", 42 => "A1", 46 => "A2");
my %beta = (39 => al(2), 40 => al(4), 42 => al(6));
my %pair = (41 => [al(1), al(2)], 46 => [al(5), al(4)]);
my %col = (39 => 0, 41 => 1, 40 => 2, 46 => 3, 42 => 4);   # columns p12, p1, p45, p5, p6
my %cname = (38 => "C", 39 => "p_{12}", 40 => "p_{45}", 41 => "p_1", 42 => "p_6", 46 => "p_5");

# A2 sheet weights c = ((2a+b)/3, (b-a)/3, -(a+2b)/3) times 3 (kept integral)
sub c3 { my ($g,$pp) = @_; my $a = pr($g,$pp->[0]); my $b = pr($g,$pp->[1]); return (2*$a+$b, $b-$a, -($a+2*$b)); }
sub fromc3 { my ($g,$pp,@cn) = @_; my $a = pr($g,$pp->[0]); my $b = pr($g,$pp->[1]);
  my $an = ($cn[0]-$cn[1])/3; my $bn = ($cn[1]-$cn[2])/3; my $da = $an-$a; my $db = $bn-$b;
  my $x = (2*$da+$db)/3; my $y = ($da+2*$db)/3;
  die "non-integral A2 transport" if $x != int($x) || $y != int($y);
  return add($g,$x,$pp->[0],$y,$pp->[1]); }
sub mod3 { my $k = shift; return (($k % 3) + 3) % 3; }
sub idxTop { my $k = mod3(shift); return (2,3,1)[$k]; }      # T^(0) -> 2, T^(1) -> 3, T^(2) -> 1
sub piGap { my $n = shift; my @p = (idxTop(2-$n));
  if ($n % 2 == 0) { push @p, idxTop(-$n), idxTop(1-$n); } else { push @p, idxTop(1-$n), idxTop(-$n); } return @p; }
sub permA2 { my ($g,$pp,@pi) = @_; my @c = c3($g,$pp); my @cn = (0,0,0); for my $i (0..2) { $cn[$pi[$i]-1] = $c[$i]; } return fromc3($g,$pp,@cn); }
sub permA2inv { my ($g,$pp,@pi) = @_; my @c = c3($g,$pp); my @cn = map { $c[$pi[$_]-1] } 0..2; return fromc3($g,$pp,@cn); }

# up passage in gap n at level L: returns (value, new root)
sub passUp { my ($L,$n,$g) = @_;
  if ($ctype{$L} eq "A1") { my $b = $beta{$L}; my $v = lp(2*$n => -pr($g,$b)); delete $v->{2*$n} if $v->{2*$n} == 0;
    return ($v, (($n % 2) && !$main::OPT{noA1refl}) ? refl($b,$g) : $g); }
  my $pp = $pair{$L}; my $a = pr($g,$pp->[0]); my $b = pr($g,$pp->[1]); my %v;
  if ($n % 2 == 0) { %v = (2*$n => -($a+$b), 2*$n+2 => -$a); } else { %v = (2*$n => -$a, 2*$n+2 => -($a+$b)); }
  for (keys %v) { delete $v{$_} if $v{$_} == 0; }
  return (\%v, permA2($g,$pp,piGap($main::OPT{gap0A2} ? 0 : $n))); }
sub passDown { my ($L,$n,$gt) = @_; my $gb;
  if ($ctype{$L} eq "A1") { $gb = (($n % 2) && !$main::OPT{noA1refl}) ? refl($beta{$L},$gt) : $gt; }
  else { $gb = permA2inv($gt,$pair{$L},piGap($main::OPT{gap0A2} ? 0 : $n)); }
  my ($v,$gt2) = passUp($L,$n,$gb); die "passDown inconsistent" unless vstr($gt2) eq vstr($gt);
  return (lpscale($v,-1,0), $gb); }

# ---------------- parse the geometry table ----------------
open(my $fh, "<", $geo) or die "cannot read $geo"; local $/; my $txt = <$fh>; close $fh;
$txt =~ s/\s+/ /g;
my @labels = ("1", "1'", "1''", "3", "2", "2'", "2''");
my %A0 = ("1" => "1/6", "1'" => "1/6", "1''" => "1/6", "3" => "1/2", "2" => "1/3", "2'" => "1/3", "2''" => "1/3");
my %data;
for my $lab (@labels) {
  my $q = quotemeta("\"$lab\" -> <|");
  $txt =~ /$q(.*?)"plateau"/ or die "no block for $lab";
  my $blk = $1;
  $blk =~ /"vertices" -> \{(.*?)\}\}, "crossings"/ or die "no vertices for $lab"; my $vs = $1 . "}";
  my @verts; while ($vs =~ /\{"(-?\d+):(-?\d+)", "([^"]*)", (\d+), "[^"]*", (-?\d+), (-?\d+)\}/g) { push @verts, [$1,$2,$3,$4,$5,$6]; }
  $blk =~ /"crossings" -> \{(.*)\}, $/ or $blk =~ /"crossings" -> \{(.*)\}/ or die "no crossings for $lab"; my $cs = $1;
  my @edges;
  while ($cs =~ /\{(-?1), \{((?:\{[^{}]*\}(?:, )?)*)\}\}/g) { my ($d,$l) = ($1,$2); my @cr;
    while ($l =~ /\{(\d+), "[^"]*", (-?\d+), (-?\d+), "([^"]*)"\}/g) { push @cr, [$1,$2,$3,$4]; }
    push @edges, [$d, \@cr]; }
  die "edges != vertices for $lab (" . scalar(@edges) . " vs " . scalar(@verts) . ")" unless @edges == @verts;
  $data{$lab} = { verts => \@verts, edges => \@edges };
}

# ---------------- derive the rows ----------------
my %obsN = ("2" => 3, "2''" => 2, "2'" => 2, "1" => 0, "1'" => 3, "1''" => 3, "3" => 3);
my %jlab = (1 => "2", 2 => "2''", 3 => "2'", 4 => "1", 5 => "1'", 6 => "1''", 7 => "3");
sub llift { my ($L,$e) = @_; return $ctype{$L} eq "A1" ? ($e-1)/2 : $e/2; }
# the vertex (c,n) of the obstacle ell_c + 2 pi i n, with its side as a superscript (none at a start)
sub vtx { my ($j,$n,$side) = @_; my $s = $side == 1 ? "^{+}" : ($side == -1 ? "^{-}" : ""); return "($jlab{$j},$n)$s"; }
our $curV = "";
my $nfail = 0; our %OPT = ();
sub derive {
my (%rows, %logs, %gend);
for my $lab (@labels) {
  my $V = $data{$lab}{verts}; my $E = $data{$lab}{edges};
  my @acc = map { lp() } 0..4; my $kcp = lp(); my $kcm = lp(); my @log;
  my ($j,$n0,$vl,$L1,$e1,$s1) = @{$V->[0]}; my $N = llift($L1,$e1);
  die "start lift" unless $N == $n0 + $obsN{$jlab{$j}};
  my $dir1 = $E->[0][0]; my $eps = ($OPT{eps1p} && $lab eq "1'") ? -1 : 1; my $g; my $sv;
  if ($ctype{$L1} eq "C") { $g = [ map { $eps*$_ } @{al(3)} ]; $sv = lp(2*$N => $eps);
    if ($lab eq "1") { $kcp = lpadd($kcp,$sv); } else { $kcm = lpadd($kcm,$sv); }
    push @log, ["start", $L1, $N, "out", $g, $sv, $g, vtx($j,$n0,0)]; }
  elsif ($ctype{$L1} eq "A1") { my $b = $beta{$L1}; my $gm = [ map { $eps*$_ } @$b ];
    if ($dir1 == 1) { $g = ($N % 2) ? refl($b,$gm) : $gm; $sv = lp(2*$N+2 => $eps, 2*$N => -$eps); }
    else { $g = $gm; $sv = lp(2*$N+2 => $eps, 2*$N => $eps); }
    $g = $gm if $main::OPT{noStartRelabel}; $acc[$col{$L1}] = lpadd($acc[$col{$L1}],$sv); push @log, ["start", $L1, $N, $dir1 == 1 ? "out" : "in", $gm, $sv, $g, vtx($j,$n0,0)]; }
  else { my $pp = $pair{$L1}; my $gm = [ map { $eps*$_ } @{$pp->[0]} ];
    if ($dir1 == 1) { $g = permA2($gm,$pp, idxTop(-$N), idxTop(2-$N), idxTop(1-$N)); $sv = lp(2*$N+2 => $eps, 2*$N-2 => -$eps); }
    else { $g = ($N % 2) ? permA2($gm,$pp,1,3,2) : $gm; $sv = lp(2*$N+2 => $eps, 2*$N => $eps, 2*$N-2 => $eps); }
    $g = $gm if $main::OPT{noStartRelabel}; $acc[$col{$L1}] = lpadd($acc[$col{$L1}],$sv); push @log, ["start", $L1, $N, $dir1 == 1 ? "out" : "in", $gm, $sv, $g, vtx($j,$n0,0)]; }
  my $doPass = sub { my ($L,$n,$d,$tag) = @_; my ($v,$gn) = ($d == 1) ? passUp($L,$n,$g) : passDown($L,$n,$g);
    push @log, [$tag, $L, $n, $d == 1 ? "up" : "down", $g, $v, $gn, $curV]; $curV = ""; $acc[$col{$L}] = lpadd($acc[$col{$L}],$v); $g = $gn; };
  for my $i (0 .. $#$E) {
    my ($d,$cr) = @{$E->[$i]};
    for my $c (@$cr) { my ($L,$el,$eh,$ty) = @$c; die "bad crossing" unless $eh == $el + 2;
      my $n = $ctype{$L} eq "A1" ? ($el+1)/2 : $el/2; $doPass->($L,$n,$d,"cross($ty)"); }
    if ($i < $#$E) {
      my ($jj,$nn,$vlab,$L,$e,$side) = @{$V->[$i+1]}; my $din = $d; my $dout = $E->[$i+1][0]; my $k = llift($L,$e);
      die "vertex lift" unless $k == $nn + $obsN{$jlab{$jj}};
      if ($ctype{$L} eq "C") { die "C vertex" unless $din == -1 && $dout == 1 && $side == 1 && $jlab{$jj} eq "1";
        my $kk = $k + ($main::OPT{hairShift} ? 1 : 0); my $v = lp(2*$kk => -pr($g,al(3))); delete $v->{2*$kk} if $v->{2*$kk} == 0; my $gn = refl(al(3),$g);
        push @log, ["hairpin", $L, $k, "ccw", $g, $v, $gn, vtx($jj,$nn,$side)]; $kcp = lpadd($kcp,$v); $g = $gn; }
      else { my ($ab,$be) = $ctype{$L} eq "A1" ? ($k+1,$k) : ($k,$k-1); $curV = vtx($jj,$nn,$side);
        if ($din == 1 && $dout == -1) { if ($side == -1) { $doPass->($L,$ab,1,"uturn"); $doPass->($L,$be,-1,"uturn"); }
                                        else { $doPass->($L,$be,1,"uturn"); $doPass->($L,$ab,-1,"uturn"); } }
        elsif ($din == -1 && $dout == 1) { if ($side == 1) { $doPass->($L,$ab,-1,"uturn"); $doPass->($L,$be,1,"uturn"); }
                                           else { $doPass->($L,$be,-1,"uturn"); $doPass->($L,$ab,1,"uturn"); } }
        elsif ($din == 1 && $dout == 1) { $doPass->($L, $side == 1 ? $be : $ab, 1, "pass"); }
        else { $doPass->($L, $side == 1 ? $ab : $be, -1, "pass"); } } } }
  my $W = lpadd($kcp,$kcm); $W = lpscale($W,-1,0);
  $rows{$lab} = [ (map { lpstr($_) } @acc), lpstr($W), lpstr($kcm) ];
  $logs{$lab} = \@log; $gend{$lab} = $g;
}
return (\%rows, \%logs, \%gend);
}
my ($rowsR, $logsR, $gendR) = derive(); my %rows = %$rowsR; my %logs = %$logsR; my %gend = %$gendR;
my %red = ("1/6" => "1/6", "2/6" => "1/3", "3/6" => "1/2", "-1/6" => "-1/6");
for my $lab (@labels) { my $g = $gend{$lab};
  # tail normalisation: A = <gamma_end, omega_3>/6 = (alpha_3-coefficient)/6
  my $A = $g->[2] . "/6"; my $Ar = $red{$A} // $A; my $ok = ($Ar eq $A0{$lab});
  printf "%-4s gamma_end = (%s), A = %s, A0 = %s : %s\n", "T[$lab]", vstr($g), $Ar, $A0{$lab}, $ok ? "PASS" : "FAIL"; $nfail++ unless $ok; }

# ---------------- expected table (as typeset) ----------------
my %expect = (
 "1"   => ["1","1","1","1","1","-1","0"],
 "1'"  => ["q^4","q^4","q^4","q^8","q^4","-q^4","0"],
 "1''" => ["q^4","q^8","q^4","q^4","q^4","-q^4","0"],
 "3"   => ["q^2 +q^4 +q^6","q^2 +q^4 +q^6","q^2 +q^4 +q^6","q^2 +q^4 +q^6","q^2 +q^4 +q^6","-q^2 -q^4 -q^6","q^6"],
 "2"   => ["q^2 +q^6","q^2 +q^6","q^2 +q^6","q^2 +q^6","q^2 +q^8","-q^2 -q^6","0"],
 "2'"  => ["q^4 +q^6","q^4 +q^6","q^4 +q^8","q^4 +q^8","q^4 +q^6","-q^4 -q^6","0"],
 "2''" => ["q^4 +q^8","q^4 +q^8","q^4 +q^6","q^4 +q^6","q^4 +q^6","-q^4 -q^6","0"]);
for my $lab (@labels) { my $r = join(" | ", @{$rows{$lab}}); my $x = join(" | ", @{$expect{$lab}});
  my $ok = ($r eq $x); printf "%-4s %s   [c^- = last] : %s\n", "T[$lab]", $r, $ok ? "PASS" : "FAIL (expected $x)"; $nfail++ unless $ok; }

# ---------------- controls: each changes one rule and must change the table ----------------
my ($nctrl, $nseen) = (0, 0);
for my $c (["eps1p", "start sign of 1' set to -1"], ["noA1refl", "A1 passages without the odd-gap reflection"],
           ["hairShift", "hairpins one lift higher"], ["gap0A2", "A2 passages with the gap-0 relabelling in every gap"],
           ["noStartRelabel", "start roots not re-expressed in the canonical chart"]) {
  %OPT = ($c->[0] => 1); my ($rr) = derive(); %OPT = (); my $mis = 0;
  for my $lab (@labels) { for my $i (0..6) { $mis++ if $rr->{$lab}[$i] ne $expect{$lab}[$i]; } }
  $nctrl++; $nseen++ if $mis > 0;
  printf "CONTROL %-55s %2d of 49 entries change : %s\n", $c->[1], $mis, $mis > 0 ? "detected" : "NOT DETECTED"; }
$nfail++ if $nseen < $nctrl;

# ---------------- comparison with agent global's event log ----------------
$/ = "\n"; open(my $gh, "<", $evg) or die; my @gl = <$gh>; close $gh; my %glog; my $cur;
for (@gl) { if (/--- T\[(.*)\]/) { $cur = $1; next; }
  if (/^\s+\{"([^"]+)", (\d+), (-?\d+), "([^"]+)", \{([^}]*)\}, ([^{]*?), \{([^}]*)\}\}/) {
    push @{$glog{$cur}}, [$1,$2,$3,$4,$5,$6,$7]; } }
sub normq { my $s = shift; $s =~ s/\s+//g; return $s; }
for my $lab (@labels) { my $mine = $logs{$lab}; my $theirs = $glog{$lab}; my $ok = (@$mine == @$theirs);
  for my $i (0 .. $#$mine) { last unless $ok; my $m = $mine->[$i]; my $t = $theirs->[$i];
    my $mt = $m->[0]; my $tt = $t->[0];
    $ok &&= ($mt eq $tt) && ($m->[1] == $t->[1]) && ($m->[2] == $t->[2]);
    my $mg = vstr($m->[4]); (my $tg = $t->[4]) =~ s/\s//g; my $ma = vstr($m->[6]); (my $ta = $t->[6]) =~ s/\s//g;
    $ok &&= ($mg eq $tg) && ($ma eq $ta);
    if ($mt ne "start") { my $mv = lpstr($m->[5]); my $tv = $t->[5]; $tv =~ s/\*//g; $tv =~ s/\s//g; $mv =~ s/\s//g; $mv =~ s/\*//g;
      # compare as polynomials: rebuild their value
      my %h; my $s = $tv; $s = "+$s" unless $s =~ /^[-+]/;
      while ($s =~ /([-+])(\d*)(q(?:\^(\d+))?)?/g) { my ($sg,$c,$qq,$ex) = ($1,$2,$3,$4); next if $c eq "" && !defined $qq;
        $c = 1 if $c eq ""; my $e = defined $qq ? ($ex // 1) : 0; $h{$e} += ($sg eq "-" ? -$c : $c); }
      for (keys %h) { delete $h{$_} if $h{$_} == 0; }
      $ok &&= (lpstr(\%h) eq lpstr($m->[5])); } }
  printf "%-4s %d events, identical to global's log: %s\n", "T[$lab]", scalar(@$mine), $ok ? "PASS" : "FAIL"; $nfail++ unless $ok; }

# ---------------- LaTeX rows ----------------
sub rtex { my $g = shift; return join("", map { $_ < 0 ? "\\bar{" . (-$_) . "}" : "$_" } @$g); }
my %ttex = ("1" => "1", "1'" => "1'", "1''" => "1''", "3" => "3", "2" => "2", "2'" => "2'", "2''" => "2''");
open(my $oh, ">", $out) or die;
for my $lab (@labels) { my $first = 1; my $i = 0;
  for my $m (@{$logs{$lab}}) { $i++;
    my ($ty,$L,$n,$d,$g,$v,$gn,$vx) = @$m; my $tyt; my $dirt; my $vt; $vx //= "";
    if ($ty eq "start") { $tyt = "start ($d)"; $dirt = ""; }
    elsif ($ty =~ /^cross\((.*)\)/) { my $k = $1; $tyt = $k eq "regular" ? "crossing" : ($k eq "1/t" ? "crossing\$^{*}\$" : "crossing\$^{\\dagger}\$"); }
    elsif ($ty eq "uturn") { $tyt = "U-turn"; } elsif ($ty eq "pass") { $tyt = "pass"; } elsif ($ty eq "hairpin") { $tyt = "hairpin"; }
    $dirt = $d eq "up" ? "\$\\uparrow\$" : ($d eq "down" ? "\$\\downarrow\$" : "");
    if ($ty eq "start") { $vt = lptex($v) . ($L == 38 ? ($lab eq "1" ? "\\ [K_{C+}]" : "\\ [K_{C-}]") : ""); }
    elsif ($ty eq "hairpin") { $vt = lptex($v) . "\\ [K_{C+}]"; } else { $vt = lptex($v); }
    my $nk = ($ty eq "start" || $ty eq "hairpin") ? "k=$n" : "n=$n";
    printf $oh "%s & %d & %s & \$%s\$ & \$%s\$ %s & %s & \$%s\$ & \$%s\$\\\\\n", ($first ? "\$T_{$ttex{$lab}}\$" : ""), $i, $tyt, $cname{$L}, $nk, $dirt, ($vx eq "" ? "" : "\$$vx\$"), (($ty eq "start" && vstr($g) ne vstr($gn)) ? rtex($g) . '\mapsto ' . rtex($gn) : rtex($g)), $vt;
    $first = 0; }
  printf $oh "\\multicolumn{8}{r}{\\footnotesize final root \$%s\$}\\\\[2pt]\n", rtex($gend{$lab});
}
close $oh;
print "wrote $out\n";
print $nfail == 0 ? "ALL CHECKS PASSED\n" : "SOME CHECKS FAILED ($nfail)\n";
exit($nfail == 0 ? 0 : 1);
