
use v5.14;
use warnings;

use require::relative q (./test-helper.pl);

use HPB::Tech::Test::Giacom::Constraints;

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

had_no_warnings;
done_testing;
