#!perl

use v5.14;
use warnings;

use require::relative q (./test-helper.pl);

use HPB::Tech::Test::Giacom::REST;

subtest q (decode_date_time ()) => sub {
	act { HPB::Tech::Test::Giacom::REST::->decode_date_time (@_) }
		q (string)
		;

	it q (should decode date in YYYY-MM-DD format)
		=> with_string => q (2016-08-10)
		=> expect      => service_date (q (2016-08-10))
		;

	it q (should decode datetime in YYYY-MM-DD HH:MM:SS format)
		=> with_string => q (2016-08-10 14:21:33)
		=> expect      => service_datetime (q (2016-08-10 14:21:33))
		;

	it q (should decode datetime in YYYY-MM-DDTHH:MM:SS format)
		=> with_string => q (2016-08-10T14:21:33)
		=> expect      => service_datetime (q (2016-08-10 14:21:33))
		;

	it q (should return undef for invalid format)
		=> with_string => q (10/08/2016)
		=> expect      => undef
		;

	it q (should return undef for invalid date)
		=> with_string => q (2016-13-01)
		=> expect      => undef
		;

	it q (should return undef for empty string)
		=> with_string => q ()
		=> expect      => undef
		;
};

not 1 and
subtest q (encode_date_time ()) => sub {
	act { HPB::Tech::Test::Giacom::REST::->encode_date_time (@_) }
		q (date_time)
		;

	it q (should encode Time::Piece date to YYYY-MM-DD HH:MM:SS format)
		=> with_date_time => service_date (q (2016-08-10))
		=> expect         => q (2016-08-10 00:00:00)
		;

	it q (should encode Time::Piece datetime to YYYY-MM-DD HH:MM:SS format)
		=> with_date_time => service_datetime (q (2016-08-10 14:21:33))
		=> expect         => q (2016-08-10 14:21:33)
		;
};

had_no_warnings;
done_testing;
