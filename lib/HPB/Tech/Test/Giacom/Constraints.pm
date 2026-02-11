
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::Constraints v1.0.0 {
	use Time::Piece;
	use Type::Utils -all;
	use Types::Standard -types;

	use Type::Library -base => -declare =>
		q (CDR_Date),
		q (CDR_Date_Num),
		q (CDR_Record),
		q (CDR_Time),
		q (CDR_Time_Num),
		q (CSV_Record),
		;

	declare CDR_Date,
		as Str,
		where {
			m (
				  ^
				  # day: 01-09, 10-29, 30-31
				  (?: (?: 0[1-9] ) | (?: [12]\d ) | (?: 3[01] ) )
				  [/]
				  # month: 01-12
				  (?: (?: 0[1-9] ) | (?: 1[012] ) )
				  [/]
				  # year: 2000-2099 (21st century)
				  20\d\d
				  $
			)x
		},
		message { q (Must be CDR date format 'dd/mm/yyyy') }
		;

	declare CDR_Time,
		as Str,
		where {
			m (
				 ^
				 # hours: 00-23
				 (?: (?: [01]\d ) | (?: 2[0-3]) )
				 [:]
				 # minutes: 00-59
				 [0-5]\d
				 [:]
				 # seconds: 00-59
				 [0-5]\d
				 $
			)x
		},
		message { q (Must be 24h time format HH:MM:SS) }
		;

	declare CDR_Date_Num,
		as Num
		;

	declare CDR_Record, as Dict [
		call_date     => Num,
		call_finished => Num,
		call_started  => Num,
		caller_id     => Str,
		cost          => Num,
		currency      => Str,
		duration      => Num,
		end_time      => Num,
		recipient     => Str,
		reference     => Str,
		type          => Str,
	];

	declare CDR_Time_Num,
		as Num
		;

	declare CSV_Record, as Dict [
		call_date => CDR_Date,
		caller_id => Str,
		cost      => Num,
		currency  => Str,
		duration  => Num,
		end_time  => CDR_Time,
		recipient => Str,
		reference => Str,
		type      => Str,
	];

	coerce CDR_Date_Num,
		from CDR_Date,
		via {
			Time::Piece::->strptime ($_, q (%d/%m/%Y))->epoch
		};

	coerce CDR_Time_Num,
		from CDR_Time,
		via {
			Time::Piece::->strptime ($_, q (%H:%M:%S))->epoch
		};

	__PACKAGE__;
}

__END__

=pod

=encoding utf8

=head1 NAME

HPB::Tech::Test::Giacom::Constraints - data constraints

=head1 SYNOPSIS

    use HPB::Tech::Test::Giacom::Constraints qw (
        CDR_Date CDR_Date_Num
        CDR_Time CDR_Time_Num
        CSV_Record
    );

    sub process_record {
        my ($record) = @_;

        die
            unless CSV_Record->check ($record)
            ;
    }

    # Coerce CDR_Date to number (epoch time)
    my $date_num = CDR_Date_Num->coerce (q (16/08/2016));

    # Coerce CDR_Time to number (seconds since midnight)
    my $time_num = CDR_Time_Num->coerce (q (14:21:33));

=head1 DESCRIPTION

Data constraint library for Giacom tech test.

=head1 CONSTRAINTS

=head2 CDR_Date

String constraint for date format: dd/mm/yyyy

=head2 CDR_Date_Num

Numeric type with coercion from C<CDR_Date>.
Converts date string to epoch time.

=head2 CDR_Time

String constraint for 24h time format: HH:MM:SS

=head2 CDR_Time_Num

Numeric type with coercion from C<CDR_Time>.
Converts time string to seconds since midnight.

=head2 CSV_Record

Dict constraint for CSV record as returned by CSV reader.

=head1 AUTHOR

Branislav Zahradník

=cut
