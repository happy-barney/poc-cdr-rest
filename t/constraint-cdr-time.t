
use v5.14;
use warnings;

use require::relative q (./test-helper.pl);

use HPB::Tech::Test::Giacom::Constraints qw (CDR_Time_Num);

testing_constraint { HPB::Tech::Test::Giacom::Constraints::CDR_Time };

assume_constraint q (accepts time with leading zeros)
	=> value  => q (01:02:03)
	;

assume_constraint q (accepts midnight)
	=> value  => q (00:00:00)
	;

assume_constraint q (accepts end of day)
	=> value  => q (23:59:59)
	;

assume_constraint q (accepts noon)
	=> value  => q (12:00:00)
	;

subtest q (coerce CDR_Time to Num) => sub {
	it q (should coerce time with leading zeros)
		=> got    { CDR_Time_Num->coerce (q (01:02:03)) }
		=> expect => 3723
		;

	it q (should coerce midnight)
		=> got    { CDR_Time_Num->coerce (q (00:00:00)) }
		=> expect => 0
		;

	it q (should coerce end of day)
		=> got    { CDR_Time_Num->coerce (q (23:59:59)) }
		=> expect => 86399
		;

	it q (should coerce noon)
		=> got    { CDR_Time_Num->coerce (q (12:00:00)) }
		=> expect => 43200
		;
};

had_no_warnings;
done_testing;
