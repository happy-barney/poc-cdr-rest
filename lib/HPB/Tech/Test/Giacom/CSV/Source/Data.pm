
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::CSV::Source::Data v1.0.0 {
	use Moo;

	use namespace::clean;

	BEGIN {
		extends q (HPB::Tech::Test::Giacom::CSV::Source);

		has data
			=> is       => ro
			=> required => 1
			;

		has _lines
			=> is      => ro
			=> lazy    => 1
			=> builder => q (_build_lines)
			;
	}

	sub _build_lines {
		my ($self) = @_;

		return [ split qr ((?<= [\n]))x, $self->data ];
	}

	sub next_line {
		my ($self) = @_;

		return shift @{ $self->_lines };
	}

	__PACKAGE__;
}

__END__

=pod

=encoding utf8

=head1 NAME

HPB::Tech::Test::Giacom::CSV::Source::Data - CSV source from string data

=head1 SYNOPSIS

    my $source = HPB::Tech::Test::Giacom::CSV::Source::Data::->new (
        data => $csv_string,
    );

    while (defined (my $line = $source->next_line)) {
        say $line;
    }

=head1 DESCRIPTION

CSV source that provides lines from string data.

=head1 METHODS

=head2 new

    my $source = HPB::Tech::Test::Giacom::CSV::Source::Data::->new (
        data => $csv_data,
    );

Creates new CSV source instance from string data.

=head2 next_line

    my $line = $source->next_line;

Returns next line, or C<undef> when no more lines available.

=head1 AUTHOR

Branislav Zahradník

=cut
