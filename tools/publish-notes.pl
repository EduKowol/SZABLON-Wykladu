use strict;
use warnings;
use utf8;
use File::Basename qw(basename);
use File::Path qw(make_path);

# Narzędzie szablonu wywoływane przez latexmkrc w trybie publikacji.
my ($latexmk_script, $source) = @ARGV;
die "Brak sciezki latexmk lub pliku zrodlowego\n" unless $latexmk_script && $source;
open(my $input, '<:encoding(UTF-8)', $source) or die "Nie mozna odczytac $source: $!\n";
my $text = do { local $/; <$input> };
close($input);
my $base = basename($source, '.tex');
make_path('tmp');
local $ENV{'LECTURE_PUBLISH_CHILD'} = 1;

for my $mode ('studenci', 'prowadzacy') {
    my $variant = $text;
    # Zmieniamy wyłącznie aktywne ustawienia w preambule, bez edycji źródła.
    my ($preamble, $body) = split(/(?=\\begin\s*\{document\})/, $variant, 2);
    die "Brak begin{document} w $source\n" unless defined $body;
    $preamble =~ s/^([ \t]*)\\lecturenotes\s*\{[^}]*\}/$1\\lecturenotes{$mode}/mg;
    $preamble =~ s/^([ \t]*)\\lectureoutput\s*\{[^}]*\}/$1\\lectureoutput{edycja}/mg;
    my $temporary = "tmp/$base-publish-$mode.tex";
    open(my $output, '>:encoding(UTF-8)', $temporary) or die "Nie mozna zapisac $temporary: $!\n";
    print {$output} $preamble, $body;
    close($output);
    print "\nPublikacja: build/$base-$mode.pdf\n";
    my $result = system($^X, $latexmk_script, '-lualatex', '-interaction=nonstopmode',
                        '-halt-on-error', "-jobname=$base-$mode", $temporary);
    die "Nie udalo sie wygenerowac wersji $mode (kod $result)\n" if $result != 0;
}
print "\nGotowe: obie wersje PDF zapisano w build/.\n";
