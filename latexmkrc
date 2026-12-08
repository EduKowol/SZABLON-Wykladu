# UWAGA DLA WINDOWS: latexmk jest skryptem napisanym w Perlu. Do lokalnej
# kompilacji potrzebne są MiKTeX oraz interpreter Perl, np. Strawberry Perl.
# Po instalacji sprawdź polecenia: perl --version oraz latexmk -v.

# Wszystkie artefakty kompilacji trafiają do jednego katalogu.
# Dzięki temu katalog główny projektu zawiera wyłącznie źródła.
$out_dir = 'build';
$aux_dir = 'build';
# LuaLaTeX i Biber korzystają z tego samego katalogu plików pomocniczych.
$emulate_aux = 1;

# Domyślnym silnikiem projektu jest LuaLaTeX.
$pdf_mode = 4;
$lualatex = 'lualatex %O %S';

# W trybie edycji standardowa nazwa PDF zachowuje podgląd w TeXstudio.
# Po kompilacji publikacja generuje obie wersje przez skrypt pomocniczy.
# %A oznacza nazwę kompilowanego pliku bez rozszerzenia.
# Jawne -jobname w poleceniu nadal pozwala nadać własną nazwę.
if (open(my $lecture_source, '<:encoding(UTF-8)', 'lecture.tex')) {
    local $/;
    my $lecture_settings = <$lecture_source>;
    close($lecture_source);
    $lecture_settings =~ s/(?<!\\)%[^\n]*//g;
    $lecture_settings = (split(/\\begin\s*\{document\}/, $lecture_settings, 2))[0];
    my @note_modes = $lecture_settings =~ /\\lecturenotes\s*\{\s*(studenci|prowadzacy)\s*\}/g;
    my $note_mode = @note_modes ? $note_modes[-1] : 'studenci';
    my @output_modes = $lecture_settings =~ /\\lectureoutput\s*\{\s*(edycja|publikacja)\s*\}/g;
    my $output_mode = @output_modes ? $output_modes[-1] : 'edycja';
    $jobname = '';
    if ($output_mode eq 'publikacja' && !$ENV{'LECTURE_PUBLISH_CHILD'}) {
        $success_cmd = '"' . $^X . '" tools/publish-notes.pl "' . $0 . '" lecture.tex';
    }
}

# Pliki usuwane przez: latexmk -C
$clean_ext .= ' run.xml bbl bcf blg synctex.gz';
