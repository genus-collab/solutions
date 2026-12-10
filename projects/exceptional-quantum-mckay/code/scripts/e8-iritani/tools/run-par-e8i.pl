#!/usr/bin/perl
# run-par-e8i.pl TREE [N] [--only=tag1,tag2,...] [--runner=PATH] [--list=FILE] [--deps=FILE] [--project=PATH] [--skip-long] [--dry]
#   The scheduler of the regeneration of scripts/e8-iritani (adapted from tools/run-par-e7i.pl of scripts/e7-iritani, 20 Oct 2026): runs the
#   entries of the run list (default TREE/e8-iritani/tools/runs-e8i.txt, lines TAG|SCRIPT|LIMIT|ARG1|ARG2|..., SCRIPT relative to TREE) from
#   the scripts tree TREE (a copy of scripts/ with e8-iritani in it), at most N at once (default 5), each only after every entry it depends
#   on (TREE/e8-iritani/tools/deps-e8i.tsv: tag, deps, layer, expect, est_s, where, class) has SUCCEEDED.  A Wolfram entry runs as
#       bash RUNNER LIMIT TREE/SCRIPT ARGS...   (RUNNER default "G:/My Drive/Projects/TypeECRC/work/e6i/run-wl-par.sh": the in-kernel
#                                                hard time limit of tc-launch.wls, no machine-wide lock; one kernel per entry)
#   a bash entry (SCRIPT ending .sh) as  bash TREE/SCRIPT  (no kernel of its own and no limit; the driver e8i-o2-s212-run starts its
#   six kernels one after the other through the same runner, so it counts as one kernel).  Every run gets the environment variable
#   PKG_PROJECT (the project folder that the package reads in place, read only: --project=PATH; default: the folder above TREE when it
#   holds CHARTER.md, else G:/My Drive/Projects/TypeECRC).  Output: TREE/logs/<tag>.log (stdout and stderr of
#   the run, nothing appended), and one row per finished run appended to TREE/logs/SUMMARY.tsv, in EXACTLY the format and verdict rule
#   of scripts/run-all.sh: tag, script, arguments (space-joined), exit code, seconds, number of lines starting PASS, number starting
#   FAIL, verdict = the last of ALL CHECKS PASSED / SOME CHECKS FAILED / N CHECK(S) FAILED / HARD TIME LIMIT / MEMORY LIMIT, else
#   ABNORMAL END, else the script's last summary line, else "no verdict line".
#   SUCCESS of an entry (what its dependants wait for) = the verdict and the FAIL count equal the expected ones of deps-e8i.tsv
#   ("ALL CHECKS PASSED;fail=0" for most entries; the information runs of lr8c1 below t0 = 5 expect "SOME CHECKS FAILED;fail=N" as their
#   original logs, decision Q12 -- and then its FAIL lines must also be exactly those of its original log in e8-iritani/logs-original;
#   a bash entry "exit=N;line=<text>": its exit code is N and a line of its log starts with <text>, e.g.
#   e8i-lr8c23-verdict-recheck-ctl "exit=1;line=VERDICT: NOT CERTIFIED", decision Q7).  An entry that does not succeed blocks its
#   dependants; the others go on.  --skip-long leaves out the entries of class long (deps-e8i.tsv; the laptop runs of Q13) and their
#   dependants (reported BLOCKED: a dependency is not selected).
#   RESTARTABLE: an entry whose log already exists and succeeds by this rule (for the ordinary entries: its verdict is ALL CHECKS PASSED
#   with no FAIL line) is skipped and counts as succeeded; any other entry is (re)run, its log overwritten.  A (re)run entry INVALIDATES
#   every entry that depends on it, directly or not, and had already succeeded: those are run again after it (printed as INVALIDATED), so
#   no succeeded entry keeps results computed from an earlier run of one of its dependencies.  The same holds across restarts: a
#   succeeded entry whose log is older than the log of one of its dependencies (that dependency ran again after it) is invalidated too.
#   With --only, an invalidated entry that cannot run now is not run; it is reported STALE (it keeps its earlier log; the next run
#   without --only runs it again) and the scheduler exits 1.  Entries are
#   started longest remaining path first (est_s of deps-e8i.tsv).  Progress lines on stdout.  Never kills anything: a run ends at its own
#   in-kernel limit.
#   STOPPING: in a terminal, Ctrl-C (SIGINT) reaches the whole foreground process group -- the scheduler AND the runs it started (bash,
#   wolframscript, the kernels); the interrupted runs end without a verdict and are run again at the next start.  To stop only the
#   scheduler (its runs go on and write their logs), end its perl process alone (kill <pid> from another terminal), or start it in the
#   background (nohup ... &) so that Ctrl-C does not reach it.
#   Refuses to start if TREE/logs/.run-par.lock exists (another scheduler on the same tree).  After a crash or a stop of the scheduler,
#   FIRST make sure that no kernel of its runs is still running -- tasklist //FI "IMAGENAME eq wolfram.exe" (Git Bash; tasklist /FI ... in
#   cmd or PowerShell) must list no wolfram.exe of that run; when in doubt, wait until it lists none (every run ends at its own limit) --
#   and only then remove the lock by hand (rmdir TREE/logs/.run-par.lock): otherwise the restart starts a second kernel on the same entry,
#   log and out/ files.  The refusal message prints the wolfram.exe processes it finds.
#   --only restricts the run to those tags (their dependencies must have succeeded already, or be in --only too); --dry prints the plan.
#   Every run gets PKG_TAG = its tag (the package header never reads the run's own log as a regenerated log and names the tag in its first
#   [pkg] line).  PRE-FLIGHT before the first run (not with --dry): the in-place reads are re-hashed against e8-iritani/cited/ (default the
#   fallback and cross-tree lists; --preflight=all every list; --preflight=none skips it, printed); on a mismatch the scheduler refuses to start.
#   Then, always, the SHARED DATA: every file of tools/pdata-e8i.sha256 (the read targets of pkgData = TREE/data and every file of their
#   folders) must be in TREE/data and in PKG_PROJECT/scripts/data with the listed sha256, and the tree's copy must keep the
#   project file's modification time (round 4), else the scheduler refuses to start (round 3).
#   (E8 pkg-fix, 20 Oct 2026: PKG_TAG, the pre-flight (review MINOR-7), the FAIL lines of the Q12 entries (MINOR-8).)
#   (E7: changed 8 Oct 2026 by pkg-fix after the static review pkg-review, MINOR-4: invalidation of dependants, lock advice, Ctrl-C wording.)
use strict; use warnings; use POSIX qw(:sys_wait_h strftime); use Time::HiRes qw(time sleep); use File::Path qw(make_path); use Digest::SHA;
my ($TREE, $N, %opt);
for my $a (@ARGV) { if ($a =~ /^--(only|runner|list|deps|project|preflight)=(.*)$/) { $opt{$1} = $2 } elsif ($a eq '--dry') { $opt{dry} = 1 } elsif ($a eq '--skip-long') { $opt{skiplong} = 1 }
  elsif (!defined $TREE) { $TREE = $a } elsif (!defined $N) { $N = $a } else { die "unexpected argument $a\n" } }
die "usage: run-par-e8i.pl TREE [N] [--only=tags] [--runner=PATH] [--list=FILE] [--deps=FILE] [--project=PATH] [--skip-long] [--preflight=fallback|all|none] [--dry]\n" unless defined $TREE;
$TREE =~ s{\\}{/}g; $TREE =~ s{/+\z}{}; $N //= 5; die "N must be a positive integer\n" unless $N =~ /^[1-9][0-9]*$/;
my $RUNNER = $opt{runner} // 'G:/My Drive/Projects/TypeECRC/work/e6i/run-wl-par.sh';
my $LIST = $opt{list} // "$TREE/e8-iritani/tools/runs-e8i.txt";
my $DEPS = $opt{deps} // "$TREE/e8-iritani/tools/deps-e8i.tsv";
(my $UP = $TREE) =~ s{/[^/]*\z}{};
my $PROJECT = $opt{project} // (-f "$UP/CHARTER.md" ? $UP : 'G:/My Drive/Projects/TypeECRC');
die "no project folder $PROJECT (--project=PATH)\n" unless -d $PROJECT;
$ENV{PKG_PROJECT} = $PROJECT;
die "no run list $LIST\n" unless -f $LIST; die "no deps $DEPS\n" unless -f $DEPS; die "no runner $RUNNER\n" unless -f $RUNNER;
my $LOGS = "$TREE/logs"; make_path($LOGS) unless $opt{dry}; my $SUM = "$LOGS/SUMMARY.tsv";   # (E8: --dry writes nothing)
sub ts { strftime('%H:%M:%S', localtime) }
sub slurp { my $f = shift; open my $h, '<:raw', $f or return undef; local $/; my $t = <$h>; close $h; return $t; }
# ---------------------------------------------------------------- the lists
my (@order, %E);
open my $lh, '<:raw', $LIST or die; while (my $l = <$lh>) { $l =~ s/\r?\n\z//; next if $l =~ /^\s*(#|\z)/;
  my @f = split /\|/, $l, -1; my ($tag, $script, $limit, @args) = @f; @args = grep { $_ ne '' } @args;
  die "duplicate tag $tag\n" if $E{$tag}; $E{$tag} = { tag => $tag, script => $script, limit => $limit, args => [@args], deps => [], expect => 'ALL CHECKS PASSED;fail=0', est => 0, class => '' };
  push @order, $tag; } close $lh;
open my $dh, '<:raw', $DEPS or die; my $hd = <$dh>;
while (my $l = <$dh>) { $l =~ s/\r?\n\z//; next if $l =~ /^\s*$/; my ($tag, $deps, $layer, $exp, $est, $where, $class) = split /\t/, $l, -1;
  next unless $E{$tag}; $E{$tag}{deps} = [grep { $_ ne '' } split /,/, $deps]; $E{$tag}{expect} = $exp if defined $exp && $exp ne ''; $E{$tag}{est} = $est || 0; $E{$tag}{class} = $class // ''; }
close $dh;
for my $t (@order) { for my $d (@{$E{$t}{deps}}) { die "$t depends on $d, which is not in the run list\n" unless $E{$d}; } }
my %only; if ($opt{only}) { %only = map { $_ => 1 } split /,/, $opt{only}; for (keys %only) { die "--only: unknown tag $_\n" unless $E{$_}; } }
if ($opt{skiplong}) { %only = map { $_ => 1 } grep { $E{$_}{class} ne 'long' } (%only ? keys %only : @order); }
# longest remaining path (est + 20 s start-up) for the start order
my %lrp; my %kids; for my $t (@order) { push @{$kids{$_}}, $t for @{$E{$t}{deps}}; }
sub lrp { my $t = shift; return $lrp{$t} if defined $lrp{$t}; my $m = 0; for my $k (@{$kids{$t} || []}) { my $v = lrp($k); $m = $v if $v > $m; } return $lrp{$t} = $E{$t}{est} + 20 + $m; }
lrp($_) for @order;
# ---------------------------------------------------------------- verdict (rule of scripts/run-all.sh) and success
sub verdictOf { my $txt = shift; my @l = split /\n/, $txt, -1;
  my ($np, $nf) = (scalar(grep { /^PASS/ } @l), scalar(grep { /^FAIL/ } @l));
  my @m = ($txt =~ /(ALL CHECKS PASSED|SOME CHECKS FAILED|[0-9]+ CHECK\(S\) FAILED|HARD TIME LIMIT|MEMORY LIMIT)/g);
  my $v = @m ? $m[-1] : '';
  if ($v eq '') { my @a = ($txt =~ /(ABNORMAL END)/g); $v = $a[-1] // ''; }
  if ($v eq '') { my @s = grep { /^SUMMARY|^checks passed [0-9]+, failed [0-9]+|; checks passed [0-9]+, failed [0-9]+/ } @l;
    if (@s) { my $x = $s[-1]; $x =~ s/\r//g; $x =~ s/[ \t]+/ /g; $x =~ s/ *\[[0-9.]* s\] *$//; $x =~ s/ *\([0-9.]* s\) *$//; $x =~ s/[;,]? *[0-9.]+ s *$//; $v = substr($x, 0, 100); } }
  $v = 'no verdict line' if $v eq '';
  return ($v, $np, $nf); }
# the original logs (tools/origlogs.txt -> e8-iritani/logs-original/<rel>): an entry expected to FAIL (decision Q12) succeeds only if its
# FAIL lines are exactly those of its original log (pkg-fix, review MINOR-8: the same verdict and count are not enough)
my %origlog; { my $ol = slurp("$TREE/e8-iritani/tools/origlogs.txt") // ''; $ol =~ s/\r//g;
  for (split /\n/, $ol) { next if /^\s*(#|\z)/; my ($t, $r) = split /\s+/; $origlog{$t} = "$TREE/e8-iritani/logs-original/$r" if defined $r; } }
sub failLines { my $x = shift // ''; $x =~ s/\r//g; return join("\n", grep { /^\s*FAIL/ } split /\n/, $x); }
sub succeeds { my ($t, $txt, $code) = @_; return 0 unless defined $txt; my $exp = $E{$t}{expect};
  if ($exp =~ /^exit=(\d+);line=(.*)$/) { my ($wc, $want) = ($1, $2); return 0 if defined $code && $code != $wc; return scalar(grep { index($_, $want) == 0 } split /\r?\n/, $txt) ? 1 : 0; }
  my ($ev, $ef) = $exp =~ /^(.*);fail=(\d+)$/ or die "bad expect '$exp' for $t\n";
  my ($v, $np, $nf) = verdictOf($txt); return 0 unless $v eq $ev && $nf == $ef;
  if ($ef > 0) { my $o = defined $origlog{$t} ? slurp($origlog{$t}) : undef; return 0 unless defined $o; return failLines($o) eq failLines($txt) ? 1 : 0; }
  return 1; }
# ---------------------------------------------------------------- state
my %state;   # pending | running | ok | failed | blocked | skipped(ok)
for my $t (@order) { $state{$t} = 'pending'; }
my $nskip = 0;
for my $t (@order) { my $log = "$LOGS/$t.log";
  if (-f $log && succeeds($t, slurp($log), undef)) { $state{$t} = 'ok'; $nskip++; } }
# INVALIDATION (MINOR-4 a).  In run-list order (every dependency comes earlier, checked here), a succeeded entry is run again if one of
# its dependencies has not succeeded (it is run again, or cannot run), is itself invalidated or stale, or has a log NEWER than the entry's
# own log (that dependency ran again after it, e.g. in an earlier --only run: so the rule also holds across restarts).  An entry that
# cannot be run now (--only does not select it or the dependency) is reported STALE instead and makes the scheduler exit 1.
my (%stale, @inval, %mt);
{ my %pos; @pos{@order} = 0 .. $#order;
  for my $t (@order) { for my $d (@{$E{$t}{deps}}) { die "run list order: $t comes before its dependency $d\n" unless $pos{$d} < $pos{$t}; } } }
for my $t (@order) { my $f = "$LOGS/$t.log"; $mt{$t} = -f $f ? (Time::HiRes::stat($f))[9] : undef; }
my $sel = sub { !%only || $only{$_[0]} };
for my $t (@order) { next unless $state{$t} eq 'ok';
  my ($why, $canrun) = ('', $sel->($t));
  for my $d (@{$E{$t}{deps}}) {
    if ($stale{$d}) { $why = "depends on $d, which is stale"; $canrun = 0; last; }
    if ($state{$d} eq 'pending') { $why = "depends on $d, which " . ($sel->($d) ? 'is run again' : 'has not succeeded and is not selected'); $canrun &&= $sel->($d); last; }
    if (defined $mt{$d} && defined $mt{$t} && $mt{$d} > $mt{$t}) { $why = "its log is older than the log of its dependency $d, which ran again after it"; last; } }
  next if $why eq '';
  if ($canrun) { $state{$t} = 'pending'; $nskip--; push @inval, $t; printf "[run-par] %s INVALIDATED %s (it succeeded before, but %s): it runs again\n", ts(), $t, $why; }
  else { $stale{$t} = 1; printf "[run-par] %s STALE %s (it succeeded before, but %s; it cannot be run now (--only): run it too)\n", ts(), $t, $why; } }
my @todo = grep { $state{$_} eq 'pending' && (!%only || $only{$_}) } @order;
for my $t (@order) { $state{$t} = 'notselected' if %only && !$only{$t} && $state{$t} eq 'pending'; }
printf "[run-par] %s tree %s; %d entries, %d already succeeded (skipped), %d invalidated, %d to run, at most %d at once; runner %s; PKG_PROJECT %s\n", ts(), $TREE, scalar(@order), $nskip, scalar(@inval), scalar(@todo), $N, $RUNNER, $PROJECT;
if ($opt{dry}) { for my $t (sort { $lrp{$b} <=> $lrp{$a} } @todo) { printf "  %-28s deps %-3d est %6.0f s  path %6.0f s\n", $t, scalar(@{$E{$t}{deps}}), $E{$t}{est}, $lrp{$t}; } exit 0; }
# PRE-FLIGHT (pkg-fix, review MINOR-7): the files that the package reads IN PLACE from PKG_PROJECT are bound by the sha256 lists of
# e8-iritani/cited/; before any run they are re-hashed and the scheduler refuses to start on a missing or changed file.  Default
# (--preflight=fallback): the in-place fallback lists cited/fallback-*.sha256 (every file of the E8 work/ folders that the package does not
# ship, about 350 MB) and the cross-tree lists (the E6/E7 files read in place); --preflight=all: every cited list (also the root inputs,
# SolFileE8Red.bin 911 MB, and the cluster copy-backs); --preflight=none: no check (printed).
{ my $mode = $opt{preflight} // 'fallback'; die "--preflight=$mode: fallback, all or none\n" unless $mode =~ /^(fallback|all|none)$/;
  if ($mode eq 'none') { printf "[run-par] %s PRE-FLIGHT skipped (--preflight=none): the in-place reads are NOT verified\n", ts(); }
  else { my $pk = slurp("$TREE/e8-iritani/PACKAGE.txt") // die "no PACKAGE.txt\n"; $pk =~ s/\r//g; my @lists;
    for my $l (split /\n/, $pk) { my @f = split /\t/, $l; next unless @f >= 6 && $f[1] =~ /^cited/;
      push @lists, $f[0] if $mode eq 'all' || $f[1] eq 'cited (in-place fallback)' || $f[5] =~ /\(cross-tree\)/; }
    my ($nf, $nb, @bad) = (0, 0); my $t0 = time;
    for my $L (sort @lists) { my $x = slurp("$TREE/e8-iritani/$L") // die "no $L\n"; $x =~ s/\r//g;
      for my $line (split /\n/, $x) { next unless $line =~ /^([0-9a-f]{64}) \*(.+)$/; my ($want, $p) = ($1, $2); my $file = "$PROJECT/$p"; $nf++;
        if (! -f $file) { push @bad, "MISSING $p ($L)"; next; } my $s = Digest::SHA->new(256); $s->addfile($file, 'b'); $nb += -s $file;
        push @bad, "CHANGED $p ($L)" if $s->hexdigest ne $want; } }
    printf "[run-par] %s PRE-FLIGHT (%s): %d cited lists, %d files (%d bytes) re-hashed in %s in %.0f s: %s\n", ts(), $mode, scalar(@lists), $nf, $nb, $PROJECT, time - $t0,
      @bad ? scalar(@bad) . ' PROBLEM(S)' : 'all equal to the cited sha256';
    if (@bad) { print "[run-par]   $_\n" for @bad[0 .. ($#bad < 49 ? $#bad : 49)]; die "refusing to start: the project files read in place differ from the cited lists (see above)\n"; } } }
# SHARED-DATA PRE-FLIGHT (pkg-fix round 3, regeneration failures F1/F2: TREE/data had no e7/): every read target of pkgData = TREE/data
# (tools/pdata-e8i.sha256, one line per P row of the package list: the files the code names and every file of their folders) must exist in
# TREE/data with the listed sha256, and PKG_PROJECT/scripts/data must hold the same bytes.  Always run (it is small), also with
# --preflight=none; on any problem the scheduler refuses to start.
{ my $L = "$TREE/e8-iritani/tools/pdata-e8i.sha256"; my $x = slurp($L) // die "no $L\n"; $x =~ s/\r//g; my ($n, @bad) = (0);
  for my $line (split /\n/, $x) { next unless $line =~ /^([0-9a-f]{64})  scripts\/(data\/.+)$/ or do { push @bad, "BAD LINE $line" if $line =~ /\S/; 0 };
    my ($want, $rel) = ($1, $2); $n++;
    for my $f ("$TREE/$rel", "$PROJECT/scripts/$rel") { if (! -f $f) { push @bad, "MISSING $f"; next; }
      my $s = Digest::SHA->new(256); $s->addfile($f, 'b'); push @bad, "CHANGED $f (sha256 " . substr($s->hexdigest, 0, 16) . "..., listed " . substr($want, 0, 16) . "...)" if $s->hexdigest ne $want; }
    # (round 4) the tree's copy keeps the project file's modification time (d8asm-a A0 reads the date of scripts/data/e8/e8-group-data.m):
    # a copy made without keeping times (cp without -p) is refused
    my ($mt, $mp) = ((stat "$TREE/$rel")[9], (stat "$PROJECT/scripts/$rel")[9]);
    push @bad, sprintf("NEW DATE %s/%s (modified %s, the project's copy %s: copy the tree keeping modification times, e.g. cp -rp)", $TREE, $rel,
      scalar(localtime($mt)), scalar(localtime($mp))) if defined $mt && defined $mp && abs($mt - $mp) > 2; }
  push @bad, "EMPTY LIST $L" unless $n;
  printf "[run-par] %s PRE-FLIGHT (shared data): %d files of tools/pdata-e8i.sha256 in %s/data and %s/scripts/data: %s\n", ts(), $n, $TREE, $PROJECT,
    @bad ? scalar(@bad) . ' PROBLEM(S)' : 'all present, all equal to the listed sha256';
  if (@bad) { print "[run-par]   $_\n" for @bad[0 .. ($#bad < 49 ? $#bad : 49)]; die "refusing to start: the shared data (scripts/data) of the tree is incomplete or differs (see above)\n"; } }
my $LOCK = "$LOGS/.run-par.lock";
unless (mkdir $LOCK) {
  my $fi = $^O eq 'MSWin32' ? '/FI' : '//FI'; my $tl = '';
  if (open my $ph, '-|', 'tasklist', $fi, 'IMAGENAME eq wolfram.exe') { local $/; $tl = <$ph> // ''; close $ph; } else { $tl = "(tasklist could not be run: $!)\n"; }
  die "refusing: $LOCK exists (another run-par-e8i.pl on this tree?).\n"
    . "If the earlier scheduler is no longer running (it crashed or was stopped), FIRST make sure that no kernel of its runs is still running:\n"
    . "  tasklist //FI \"IMAGENAME eq wolfram.exe\"   (Git Bash; tasklist /FI \"IMAGENAME eq wolfram.exe\" in cmd or PowerShell)\n"
    . "must list no wolfram.exe of that run (when in doubt, wait until it lists none: every run ends at its own limit); only then remove the\n"
    . "lock by hand:  rmdir \"$LOCK\"   -- otherwise the restart starts a second kernel on the same entry, log and out/ files.\n"
    . "wolfram.exe processes now:\n$tl"; }
unless (-f $SUM) { open my $s, '>:raw', $SUM or die; print $s join("\t", qw(tag script args exit seconds pass fail verdict)) . "\n"; close $s; }
my (%pid2tag, %start); my $running = 0; my ($nok, $nfail, $nblock) = (0, 0, 0);
sub ready { my $t = shift; return 0 unless $state{$t} eq 'pending'; for my $d (@{$E{$t}{deps}}) { return 0 unless $state{$d} eq 'ok'; } return 1; }
sub blockFrom { my $t = shift; for my $k (@{$kids{$t} || []}) { next unless $state{$k} eq 'pending'; $state{$k} = 'blocked'; $nblock++;
    printf "[run-par] %s BLOCKED %s (depends on %s)\n", ts(), $k, $t; blockFrom($k); } }
for my $t (@order) { if ($state{$t} eq 'pending') { for my $d (@{$E{$t}{deps}}) { if ($state{$d} eq 'notselected') { $state{$t} = 'blocked'; $nblock++;
        printf "[run-par] %s BLOCKED %s (dependency %s has not succeeded and is not selected)\n", ts(), $t, $d; last; } } } }
sub launch { my $t = shift; my $e = $E{$t}; my $log = "$LOGS/$t.log"; my $sp = "$TREE/$e->{script}";
  die "no script $sp\n" unless -f $sp;
  my $pid = fork(); die "fork failed\n" unless defined $pid;
  if ($pid == 0) { $ENV{PKG_TAG} = $t;   # the header reads it: a run never reads its own log as a "regenerated" log; [pkg] lines name the tag
    open STDIN, '<', '/dev/null'; open STDOUT, '>:raw', $log or die; open STDERR, '>&', \*STDOUT;
    if ($e->{script} =~ /\.sh$/) { exec('bash', $sp) } else { exec('bash', $RUNNER, $e->{limit}, $sp, @{$e->{args}}) } die "exec failed\n"; }
  $pid2tag{$pid} = $t; $start{$t} = time; $state{$t} = 'running'; $running++;
  printf "[run-par] %s start %-26s (%d running) %s %s\n", ts(), $t, $running, $e->{script}, join(' ', @{$e->{args}}); }
sub finish { my ($pid, $status) = @_; my $t = delete $pid2tag{$pid}; return unless defined $t; $running--;
  my $e = $E{$t}; my $secs = int(time - $start{$t} + 0.5); my $code = $status >> 8; my $txt = slurp("$LOGS/$t.log") // '';
  my ($v, $np, $nf) = verdictOf($txt);
  open my $s, '>>:raw', $SUM or die; print $s join("\t", $t, $e->{script}, join(' ', @{$e->{args}}), $code, $secs, $np, $nf, $v) . "\n"; close $s;
  my $ok = succeeds($t, $txt, $code);
  $state{$t} = $ok ? 'ok' : 'failed'; $ok ? $nok++ : $nfail++;
  printf "[run-par] %s done  %-26s exit %d, %d s, PASS %d, FAIL %d, %s  [%s]\n", ts(), $t, $code, $secs, $np, $nf, $v, $ok ? 'OK' : "NOT AS EXPECTED ($e->{expect})";
  blockFrom($t) unless $ok; }
while (1) {
  my @r = sort { $lrp{$b} <=> $lrp{$a} } grep { ready($_) } @order;
  while ($running < $N && @r) { launch(shift @r); }
  last if $running == 0 && !grep { ready($_) } @order;
  my $pid = waitpid(-1, 0); last if $pid <= 0 && $running == 0;
  finish($pid, $?) if $pid > 0;
  my $left = grep { $state{$_} eq 'pending' } @order;
  printf "[run-par] %s progress: %d ok, %d not as expected, %d blocked, %d running, %d waiting\n", ts(), $nok + $nskip, $nfail, $nblock, $running, $left;
}
rmdir $LOCK;
my @bad = grep { $state{$_} eq 'failed' } @order; my @blk = grep { $state{$_} eq 'blocked' } @order; my @pend = grep { $state{$_} eq 'pending' } @order;
my @stl = grep { $stale{$_} } @order;
printf "[run-par] %s finished: %d succeeded (%d skipped as already done), %d invalidated at the start, %d not as expected, %d blocked, %d not run, %d stale\n",
  ts(), $nok + $nskip, $nskip, scalar(@inval), scalar(@bad), scalar(@blk), scalar(@pend), scalar(@stl);
print "[run-par] not as expected: @bad\n" if @bad; print "[run-par] blocked: @blk\n" if @blk;
print "[run-par] stale (succeeded before a dependency was run again; not selected by --only): @stl\n" if @stl;
exit((@bad || @blk || @pend || @stl) ? 1 : 0);
