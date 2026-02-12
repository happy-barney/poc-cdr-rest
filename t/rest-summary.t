
use v5.14;
use warnings;

use require::relative q (./test-helper.pl);

assume_operation q (can fetch summary for all test data)
	=> request_uri    => q (/api/v1/summary)
	=> request_method => q (POST)
	=> request_data   => {
		time_from => q (2016-08-10),
		time_to   => q (2016-08-20),
	}
	=> expect_status  => & HTTP_OK
	=> expect_data    => {
		count    => 23,
		duration => 8908,
	};

assume_operation q (can fetch partial summary filtered by type)
	=> request_uri    => q (/api/v1/summary)
	=> request_method => q (POST)
	=> request_data   => {
		time_from => q (2016-08-10),
		time_to   => q (2016-08-20),
		type      => 1,
	}
	=> expect_status  => & HTTP_OK
	=> expect_data    => {
		count    => 5,
		duration => 4251,
	};

assume_operation q (can fetch partial summary filtered by time range)
	=> request_uri    => q (/api/v1/summary)
	=> request_method => q (POST)
	=> request_data   => {
		time_from => q (2016-08-10),
		time_to   => q (2016-08-17),
	}
	=> expect_status  => & HTTP_OK
	=> expect_data    => {
		count    => 16,
		duration => 8546,
	};

had_no_warnings;
done_testing;
