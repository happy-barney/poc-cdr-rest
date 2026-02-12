
use v5.14;
use warnings;

use require::relative q (./test-helper.pl);

assume_operation q (can fetch existing CDR)
	=> request_uri   => q (/api/v1/cdr/C5DA9724701EEBBA95CA2CC5617BA93E4)
	=> expect_status => & HTTP_OK
	=> expect_data   => {
		call_date     => q (2016-08-16),
		call_finished => q (2016-08-16 14:21:33),
		call_started  => q (2016-08-16 14:20:50),
		caller_id     => q (441216000000),
		cost          => q (0.000),
		currency      => q (GBP),
		duration      => 43,
		recipient     => q (448000000000),
		reference     => q (C5DA9724701EEBBA95CA2CC5617BA93E4),
		type          => 2,
	};

assume_operation q (gets notification of non-existing CDR)
	=> request_uri   => q (/api/v1/cdr/non-existing)
	=> expect_status => & HTTP_NOT_FOUND
	=> expect_data   => {
		error => {
			error_code => q (not_found),
			message    => q (CDR not found),
		}
	};

had_no_warnings;
done_testing;
