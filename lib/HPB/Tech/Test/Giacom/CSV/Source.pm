
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::CSV::Source v1.0.0 {
	use Moo;

	use namespace::clean;

	sub next_line;

	__PACKAGE__;
}

__END__

=pod

=encoding utf8

=head1 NAME

HPB::Tech::Test::Giacom::CSV::Source - interface-like class for CSV sources

=head1 SYNOPSIS

    package HPB::Tech::Test::Giacom::CSV::Source::MySource {
        use Moo;
        extends q (HPB::Tech::Test::Giacom::CSV::Source);

        sub next_line {
            my ($self) = @_;
            # Return next line or undef
        }
    }

=head1 DESCRIPTION

Base class for CSV source implementations.

=head1 METHODS

=head2 next_line

    my $line = $source->next_line;

Must be implemented by subclass.
Returns next line, or C<undef> when no more lines available.

=head1 AUTHOR

Branislav Zahradník

=cut
