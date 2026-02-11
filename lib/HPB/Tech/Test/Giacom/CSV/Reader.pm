
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::CSV::Reader v1.0.0 {
	use Moo;

	use Text::CSV_XS;
	use Types::Standard (
		q (InstanceOf),
		q (Num),
	);

	use HPB::Tech::Test::Giacom::CSV::Source;
	use HPB::Tech::Test::Giacom::Constraints (
		q (CDR_Date_Num),
		q (CDR_Time_Num),
	);

	use namespace::clean;

	BEGIN {
		has csv
			=> is       => ro
			=> lazy     => 1
			=> default  => sub { Text::CSV_XS::->new ({ binary => 1, auto_diag => 1 }) }
			=> init_arg => undef
			;

		has headers
			=> is        => ro
			=> lazy      => 1
			=> builder   => _next_fields
			=> init_arg  => undef
			;

		has source
			=> is       => ro
			=> isa      => InstanceOf [HPB::Tech::Test::Giacom::CSV::Source::]
			=> required => 1
			;
	}

	sub BUILD {
		my ($self) = @_;

		# force headers to be initialized
		$self->headers;
	}

	sub _next_fields {
		my ($self) = @_;

		return
			unless my $line = $self->source->next_line
			;

		$self->csv->parse ($line);

		return [ $self->csv->fields ];
	}

	sub next_record {
		my ($self) = @_;

		return
			unless my $headers = $self->headers
			;

		return
			unless my $fields  = $self->_next_fields
			;

		my %record;
		@record{@$headers} = @$fields;

		$record{call_date} = CDR_Date_Num->coerce ($record{call_date});
		$record{end_time}  = CDR_Time_Num->coerce ($record{end_time});

		if (Num->check ($record{duration})) {
			$record{call_finished} = $record{call_date} + $record{end_time};
			$record{call_started}  = $record{call_finished} - $record{duration};
		}

		return \ %record;
	}

	__PACKAGE__;
}

__END__

=pod

=encoding utf8

=head1 NAME

HPB::Tech::Test::Giacom::CSV::Reader - CSV data reader

=head1 SYNOPSIS

    my $reader = HPB::Tech::Test::Giacom::CSV::Reader::->new (
        source => $source,
    );

    while (my $record = $reader->next_line) {
        say $record->{caller_id};
    }

=head1 DESCRIPTION

CSV reader that provides iterator-based access to CSV data.
Uses a source object to retrieve raw CSV lines.

=head1 METHODS

=head2 new

    my $reader = HPB::Tech::Test::Giacom::CSV::Reader::->new (
        source => $source,
    );

Creates new CSV reader instance with given source.

=head2 next_line

    my $record = $reader->next_line;

Returns next record as hashref, or C<undef> when no more records available.
Headers from first line are used as hash keys.

=head1 AUTHOR

Branislav Zahradník
