
use v5.14;
use warnings;

use require::relative q (./test-helper.pl);

use HPB::Tech::Test::Giacom::Constraints;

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

had_no_warnings;
done_testing;
