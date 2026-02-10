
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::Constraints v1.0.0 {
	use Type::Library -base => -declare =>
		q (CDR_Date),
		q (CDR_Time),
		q (CSV_Record),
		;

	use Type::Utils -all;
	use Types::Standard -types;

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

	__PACKAGE__;
}

__END__

=pod

=encoding utf8

=head1 NAME

HPB::Tech::Test::Giacom::Constraints - data constraints

=head1 SYNOPSIS

    use HPB::Tech::Test::Giacom::Constraints qw (CSV_Record);

    sub process_record {
        my ($record) = @_;

        die unless CSV_Record->check ($record);
    }

=head1 DESCRIPTION

Data constraint library for Giacom tech test.

=head1 CONSTRAINTS

=head2 CDR_Date

String constraint for date format: dd/mm/yyyy

=head2 CDR_Time

String constraint for 24h time format: HH:MM:SS

=head2 CSV_Record

Dict constraint for CSV record as returned by CSV reader.

=head1 AUTHOR

Branislav Zahradník

=cut
