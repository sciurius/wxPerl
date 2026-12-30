#!/usr/bin/perl -w

# wxPerl duplicates the declaration of some classes private to the wxWidgets
# sources: check that their layout matches the wxWidgets version in use

use strict;
use Wx;
use Wx::Ribbon;
use lib '../../t';
use Tests_Helper 'in_frame';
use Test::More tests => 22;

sub size_is {
    my( $bitmap, $w, $h, $name ) = @_;
    is( join( 'x', $bitmap->GetWidth, $bitmap->GetHeight ), "${w}x$h", $name );
}

in_frame( sub {
    my $this = shift;
    my $bar = Wx::RibbonBar->new( $this, -1 );
    my $page = Wx::RibbonPage->new( $bar, -1, 'Page' );
    my $panel = Wx::RibbonPanel->new( $page, -1 );
    my $bitmap = Wx::Bitmap->new( 32, 24, -1 );

    my $toolbar = Wx::RibbonToolBar->new( $panel, -1 );
    my $tool = $toolbar->AddTool( 4242, $bitmap, Wx::wxNullBitmap(),
                                  'Tool help', Wx::wxRIBBON_BUTTON_TOGGLE(),
                                  { name => 'tool' } );
    is( $tool->GetId, 4242, 'tool id' );
    is( $tool->GetKind, Wx::wxRIBBON_BUTTON_TOGGLE(), 'tool kind' );
    is( $tool->GetState & ~3, 0, 'tool state' );
    is( $tool->GetHelpString, 'Tool help', 'tool help string' );
    is( $tool->GetClientData->{name}, 'tool', 'tool client data' );
    size_is( $tool->GetBitmap, 32, 24, 'tool bitmap' );
    $tool->SetClientData( { name => 'new tool' } );
    is( $toolbar->GetToolClientData( 4242 )->{name}, 'new tool',
        'tool client data changed' );
    $tool->SetClientData( undef );
    ok( !defined $toolbar->GetToolClientData( 4242 ), 'tool client data reset' );

    my $buttonbar = Wx::RibbonButtonBar->new( $panel, -1 );
    my $button = $buttonbar->AddButton( 4343, 'Label', $bitmap, 'Button help',
                                        Wx::wxRIBBON_BUTTON_DROPDOWN() );
    is( $button->GetId, 4343, 'button id' );
    is( $button->GetKind, Wx::wxRIBBON_BUTTON_DROPDOWN(), 'button kind' );
    is( $button->GetState, 0, 'button state' );
    is( $button->GetLabel, 'Label', 'button label' );
    is( $button->GetHelpString, 'Button help', 'button help string' );
    is( $button->GetLargestSize, Wx::wxRIBBON_BUTTONBAR_BUTTON_LARGE(),
        'button largest size' );
    ok( !$button->GetBitmapLarge->IsOk, 'button bitmap not available' );
    ok( !defined $button->GetClientData, 'button without client data' );
    $button->SetClientData( { name => 'button' } );
    is( $button->GetClientData->{name}, 'button', 'button client data' );
    $button->SetClientData( undef );
    ok( !defined $button->GetClientData, 'button client data reset' );

    my $gallery = Wx::RibbonGallery->new( $panel, -1 );
    my $item = $gallery->Append( $bitmap, 4444 );
    size_is( $item->GetBitmap, 32, 24, 'gallery item bitmap' );
    $item->SetBitmap( Wx::Bitmap->new( 16, 12, -1 ) );
    size_is( $item->GetBitmap, 16, 12, 'gallery item bitmap changed' );
    $item->SetClientData( { name => 'item' } );
    is( $gallery->GetItemClientData( $item )->{name}, 'item',
        'gallery item client data' );
    $item->SetIsVisible( 0 );
    ok( !$item->IsVisible, 'gallery item visibility' );
} );

# local variables:
# mode: cperl
# end:
