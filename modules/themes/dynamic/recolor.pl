# Recolours a Catppuccin Mocha theme in place: recolor.pl FROM.json TO.json FILE...
# Palette colours are swapped one to one. Anything else (shades the theme mixed
# itself) loses most of its saturation and some brightness.
use strict;
use warnings;
use JSON::PP;

sub slurp { local $/; open my $f, '<', $_[0] or die "$_[0]: $!"; return scalar <$f> }

my ($from, $to) = map { decode_json(slurp($_)) } (shift, shift);
my %map = map { lc $from->{$_} => lc $to->{$_} } keys %$to;
# Mauve and the accent are the same colour in Catppuccin
$map{lc $from->{accent}} = lc $to->{accent};
# The GTK theme takes its foreground from the light Latte palette
$map{'#eff1f5'} = lc $to->{text};

sub convert {
    my @c = @_;
    my $hex = sprintf '#%02x%02x%02x', @c;
    return map { hex } $map{$hex} =~ /[0-9a-f]{2}/g if $map{$hex};
    my $grey = 0.3 * $c[0] + 0.59 * $c[1] + 0.11 * $c[2];
    return map { int(0.88 * ($grey + 0.2 * ($_ - $grey)) + 0.5) } @c;
}

for my $file (@ARGV) {
    my $text = slurp($file);
    # The optional last pair is an alpha channel
    $text =~ s{\#([0-9a-fA-F]{6})([0-9a-fA-F]{2})?(?![0-9a-zA-Z_-])}{my $alpha = $2 // ""; sprintf("#%02x%02x%02x", convert(map { hex } $1 =~ /../g)) . $alpha}ge;
    $text =~ s{(rgba?)\(\s*(\d+),\s*(\d+),\s*(\d+)}{"$1(" . join ', ', convert($2, $3, $4)}ge;
    open my $out, '>', $file or die "$file: $!";
    print $out $text;
}
