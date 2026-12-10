use strict; use warnings; use Math::BigRat;
# independent sanity check of the item-5 rate data (levels, phases, rho_S, a*, c(a))
my @dd = (1,1,1,2,3,4); my @marks = (1,2,3,2,1,2);
my %kv = (C=>[2,4,6,4,2,3], E12=>[2,5,6,4,2,3], E45=>[2,4,6,5,2,3], p1=>[4,5,6,4,2,3], p6=>[2,4,6,4,2,4], p5=>[2,4,6,5,4,3]);
for my $c (sort keys %kv) { my ($L,$m)=(0,0); for my $j (0..5){ $L+=$kv{$c}[$j]*$dd[$j]; $m+=$kv{$c}[$j]*$marks[$j]; }
  my $ph = Math::BigRat->new(-2*$m, 24); print "$c level $L phase/pi $ph\n"; }
# pairwise differences comparable componentwise
my @k = sort keys %kv;
for my $i (0..$#k) { for my $j ($i+1..$#k) { my @d = map { $kv{$k[$j]}[$_]-$kv{$k[$i]}[$_] } 0..5;
  my ($pos,$neg)=(0,0); for (@d){ $pos++ if $_>0; $neg++ if $_<0; }
  if (!($pos && $neg)) { my $g=0; for (@d){ my $a=abs($_); ($g,$a)=($a,$g%$a) while $a; } print "comparable $k[$j]-$k[$i] = (@d) gcd $g\n"; } } }
sub R { Math::BigRat->new(@_) }
sub min { my $m = shift; for (@_) { $m = $_ if $_ < $m } $m }
my $INF = R(10**9);
sub tail { my ($A,$L)=@_;
  if ($A eq 'base') { return $L - 38 }
  if ($A eq '12') { return $L <= 39 ? 39-$L : ($L <= 41 ? min(($L-39)/2,(41-$L)/2) : ($L-41)/3) }
  if ($A eq '45') { return $L <= 40 ? 40-$L : ($L <= 46 ? min(($L-40)/2,(46-$L)/2) : ($L-46)/3) }
  if ($A eq '6') { return $L <= 42 ? 42-$L : ($L-42)/2 } }
my @lev = (38,39,40,41,42,46); my %arm = (38=>'base',39=>'12',40=>'45',41=>'12',42=>'6',46=>'45');
my %own = (38=>1,39=>1,40=>2,41=>1,42=>4,46=>3);
sub region { my ($L,$S)=@_; for my $i (0..4) { return $lev[$i] if $L < $S->[$i] } return 46 }
sub rho { my ($L,$S)=@_; my $reg = region($L,$S); my $on = grep { $_ == $L } @$S;
  my @c; for my $A ('base','12','45','6') { next if (!$on && $A eq $arm{$reg}); push @c, tail($A,$L) }
  push @c, R($own{$reg}); push @c, 40-$L if $reg==39; push @c, 43-$L if $reg==40; return min(@c) }
for my $set (['opt',[R(77,2),R(119,3),R(81,2),R(167,4),R(44)]], ['half',[R(77,2),R(79,2),R(81,2),R(83,2),R(44)]]) {
  my ($nm,$S)=@$set; my ($mr,$astar,$at)=($INF,$INF,undef);
  # fine rational grid on [38, 60] with step 1/240 plus split points
  my %pts; for my $n (0..22*240) { $pts{R(38*240+$n,240)->bstr} = 1 } $pts{$_->bstr}=1 for @$S;
  my @P = map { R($_) } keys %pts;
  for my $L (@P) { my $r = rho($L,$S); $mr = $r if $r < $mr; if ($L < 46) { my $q = $r/(46-$L); if ($q < $astar) { $astar=$q; $at=$L } } }
  print "$nm: min rho $mr; a* $astar at L $at\n";
  print "  rho at splits: ", join(", ", map { $_->bstr.'->'.rho($_,$S)->bstr } @$S), "\n";
  print "  rho at levels: ", join(", ", map { $_.'->'.rho(R($_),$S)->bstr } @lev), "\n";
  for my $a (R(1,100),R(2,100),R(3,100),R(1,22),R(1,23)) { my $c=$INF; for my $L (@P) { my $v = rho($L,$S)+$a*($L-38); $c=$v if $v<$c } print "  a=$a c(a)=$c 8a=".(8*$a)." diff=".($c-8*$a)."\n" } }
