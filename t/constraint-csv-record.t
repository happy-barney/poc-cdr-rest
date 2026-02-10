
use v5.14;
use warnings;

use require::relative q (./test-helper.pl);

use HPB::Tech::Test::Giacom::Constraints;

testing_constraint { HPB::Tech::Test::Giacom::Constraints::CSV_Record };

assume_constraint q (accepts CDR record)
	=> value => {
		call_date => q (20/01/2010),
		caller_id => q (4401202010),
		cost      => 0.333,
		currency  => q (GBP),
		duration  => 100,
		end_time  => q (10:20:30),
		recipient => q (4410202010),
		reference => q (some-reference),
		type      => 1,
	};

had_no_warnings;
done_testing;
