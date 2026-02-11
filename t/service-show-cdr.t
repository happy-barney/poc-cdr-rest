
use v5.14;
use strict;

use require::relative q (./test-helper.pl);

use HPB::Tech::Test::Giacom::Service::Show_CDR;

testing_service { HPB::Tech::Test::Giacom::Service::Show_CDR:: };

assume_service q (returns known CDR)
	=> arguments => [ reference => q (C5DA9724701EEBBA95CA2CC5617BA93E4) ]
	=> expect    => {
		call_date     => expect_service_datetime (q (2016-08-16 00:00:00)),
		call_finished => expect_service_datetime (q (2016-08-16 14:21:33)),
		call_started  => expect_service_datetime (q (2016-08-16 14:20:50)),
		caller_id     => q (441216000000),
		cost          => q (0.000),
		currency      => q (GBP),
		duration      => 43,
		recipient     => q (448000000000),
		reference     => q (C5DA9724701EEBBA95CA2CC5617BA93E4),
		type          => 2,
	};

assume_service q (returns `undef` for unknown reference)
	=> arguments => [ reference => q (unknown) ]
	=> expect    => undef
	;

assume_service q (throws an error when `reference` argument is missing)
	=> arguments => [ ]
	=> throws    => [ required_argument => q (reference) ]
	;

had_no_warnings;
done_testing;

