#!/usr/bin/perl -w

use strict;
use Wx qw(wxBITMAP_TYPE_ICO);
use lib './t';
use Test::More 'tests' => 13;
use Fatal qw(open);
use File::Temp;

my $app = Wx::SimpleApp->new;
Wx::InitAllImageHandlers;

sub _slurp {
    local $/;
    open my $fh, '< :raw', $_[0];
    return <$fh>;
}

# plain Perl handle (file)
{
    open my $fh, '< :raw', 'wxpl.ico';
    my $img = Wx::Image->new( $fh, wxBITMAP_TYPE_ICO );
    ok( $img->Ok );
    is( $img->GetWidth, 32 );
}

# in-memory file (uses PerlIO, hasn't a filehandle
SKIP: {
    skip 'Perl 5.8 required', 2 if $] < 5.008;

    my $data = _slurp( 'wxpl.ico' );
    open my $fh, '<', \$data;
    my $img = Wx::Image->new( $fh, wxBITMAP_TYPE_ICO );
    ok( $img->Ok );
    is( $img->GetWidth, 32 );
    
}

# Tied filehandles
SKIP: {
    eval { require IO::String };
    skip 'IO::String required', 2 if $@;

    my $data = _slurp( 'wxpl.ico' );
    my $fh = IO::String->new( $data );
    my $img = Wx::Image->new( $fh, wxBITMAP_TYPE_ICO );
    ok( $img->Ok );
    is( $img->GetWidth, 32 );
}

SKIP: {
    eval { require IO::Scalar };
    skip 'IO::Scalar required', 2 if $@;

    my $data = _slurp( 'wxpl.ico' );
    my $fh = IO::Scalar->new( \$data );
    my $img = Wx::Image->new( $fh, wxBITMAP_TYPE_ICO );
    ok( $img->Ok );
    is( $img->GetWidth, 32 );
}

# Wx::InputStream::READLINE
SKIP: {
    eval { require Wx::FS };
    skip 'Wx::FS required', 5 if $@;

    my( $out, $file ) = File::Temp::tempfile( UNLINK => 1 );
    binmode $out;
    print $out "first\n", 'x' x 100, "\n", "last";
    close $out;

    my $fsfile = Wx::FileSystem->new->OpenFile( $file );
    my $fh = $fsfile->GetStream;
    my $line = <$fh>;
    ok( $line, 'line read from the stream is true' );
    is( $line, "first\n" );
    is( scalar <$fh>, 'x' x 100 . "\n", 'long line' );
    is( scalar <$fh>, 'last', 'line without newline' );
    is( scalar <$fh>, undef, 'end of file' );
}
