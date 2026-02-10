
use v5.14;
use warnings;

use require::relative q (./test-helper.pl);

use HPB::Tech::Test::Giacom::Constraints qw (CDR_Date_Num);

testing_constraint { HPB::Tech::Test::Giacom::Constraints::CDR_Date };

assume_constraint q (accepts date with leading zeros)
	=> value  => q (01/02/2016)
	;

assume_constraint q (accepts dd/mm date)
	=> value  => q (25/08/2016)
	;

assume_constraint q (doesn't accept mm/dd date)
	=> value  => q (08/25/2016)
	=> expect => expect_false
	;

subtest q (coerce CDR_Date to Num) => sub {
	it q (should coerce date with leading zeros)
		=> got    { CDR_Date_Num->coerce (q (01/02/2016)) }
		=> expect => 1454284800
		;

	it q (should coerce date where day cannot be month)
		=> got    { CDR_Date_Num->coerce (q (25/08/2016)) }
		=> expect => 1472083200
		;

	it q (should coerce start of century)
		=> got    { CDR_Date_Num->coerce (q (01/01/2000)) }
		=> expect => 946684800
		;

	it q (should coerce end of century)
		=> got    { CDR_Date_Num->coerce (q (31/12/2099)) }
		=> expect => 4102358400
		;
};

had_no_warnings;
done_testing;
