#/usr/bin/env perl
use diagnostics;
use warnings;
use strict;

#packages
use List::Util qw{reduce};

# read all input
open my $fh, '<', $ARGV[0] or die $!;
chomp(my @lines = <$fh>);
close $fh;

# generate a list of sorted indexes
my $date_pattern = qr/^\[([^\[]+)\].+$/;
my @indexes = (0..scalar @lines - 1);
my @epochs = map {
    $_ =~ /$date_pattern/;
    qx/date --date="$1" -u +%s/;
} @lines;
my @sorted_indexes = sort { $epochs[$a] <=> $epochs[$b] } @indexes;

my $current_guard_id;
my %minutes_asleep_map;
my $currently_asleep = 0;
my $info_pattern = qr/^\[\d{4}-\d\d-\d\d \d\d:(\d\d)\] [^ ]+ (?|#(\d+)|(up)|(asleep)).*$/;

foreach (@sorted_indexes) {
    $lines[$_] =~ /$info_pattern/;
    my $info_message = $2;
    my $info_minute = $1;

    if ($info_message =~ /asleep/) {
        $currently_asleep = 1;
    }

    if ($info_message =~ /up/) {
        $currently_asleep = 0;
        next;
    }

    if ($currently_asleep) {
        $minutes_asleep_map{$info_minute}->{$current_guard_id}++;
        next;
    }
    $current_guard_id = int $info_message;
}

foreach my $key (keys %minutes_asleep_map) {

    my $local_sleepiest_guard = reduce {
        $minutes_asleep_map{$key}->{$a} > $minutes_asleep_map{$key}->{$b} ? $a : $b
    } keys %{$minutes_asleep_map{$key}};

    $minutes_asleep_map{$key} = [ $local_sleepiest_guard, $minutes_asleep_map{$key}->{$local_sleepiest_guard} ];
}

my $winner_minute = reduce { $minutes_asleep_map{$a}[1] > $minutes_asleep_map{$b}[1] ? $a : $b  } keys %minutes_asleep_map;
my $winner_guard = $minutes_asleep_map{$winner_minute}[0];
print $winner_guard * $winner_minute, "\n";
