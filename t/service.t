#!perl

use v5.14;
use warnings;

use require::relative q (./test-helper.pl);

use HPB::Tech::Test::Giacom::Service;

testing_service { HPB::Tech::Test::Giacom::Service:: };

# we don't need model with any data in this test
arrange_model { model_dummy };

subtest q (new ()) => sub {
	it q (should build service with default arguments)
		=> got    { service }
		=> expect =>
			& expect_blessed (HPB::Tech::Test::Giacom::Service::)
			& expect_methods (max_time_period_days    => 31)
			& expect_methods (max_time_period_seconds => 31 * 86_400)
		;

	it q (should build service with custom max days)
		=> got    { service (max_time_period_days => 3) }
		=> expect =>
			& expect_blessed (HPB::Tech::Test::Giacom::Service::)
			& expect_methods (max_time_period_days    => 3)
			& expect_methods (max_time_period_seconds => 3 * 86_400)
		;
};

subtest q (ensure_required_argument ()) => sub {
	act { service->ensure_required_argument (name => @_) }
		q (arguments)
		;

	it q (should throw an error when argument is missing)
		=> with_arguments => {}
		=> throws         => [ required_argument => q (name) ]
		;

	it q (should throw an error when argument is provided but its value is `undef`)
		=> with_arguments => { name => undef }
		=> throws         => [ required_argument => q (name) ]
		;

	it q (should return argument value)
		=> with_arguments => { name => q (foo) }
		=> expect         => q (foo)
		;
};

subtest q (ensure_required_epoch ()) => sub {
	act { service->ensure_required_epoch (name => @_) }
		q (arguments)
		;

	it q (should throw an error when argument is missing)
		=> with_arguments => {}
		=> throws         => [ required_argument => q (name) ]
		;

	it q (should throw an error when argument is provided but its value is `undef`)
		=> with_arguments => { name => undef }
		=> throws         => [ required_argument => q (name) ]
		;

	it q (should return argument value when it is numeric)
		=> with_arguments => { name => 123 }
		=> expect         => 123
		;

	it q (should return epoch value when argument is Time::Piece instance)
		=> with_arguments => { name => service_date (q (2016-08-10)) }
		=> expect         => 1470787200 # 2016-08-10 00:00:00
		;
};

subtest q (ensure_valid_time_from ()) => sub {
	act { service->ensure_valid_time_from (@_) }
		q (arguments)
		;

	it q (should throw an error when argument is missing)
		=> with_arguments => { }
		=> throws         => [ required_argument => q (time_from) ]
		;

	it q (should throw an error when argument is provided but its value is `undef`)
		=> with_arguments => { time_from => undef }
		=> throws         => [ required_argument => q (time_from) ]
		;

	it q (should return argument value)
		=> with_arguments => { time_from => 123 }
		=> expect         => 123
		;

	it q (should return epoch value when argument is Time::Piece instance)
		=> with_arguments => { time_from => service_date (q (2016-08-10)) }
		=> expect         => 1470787200 # 2016-08-10 00:00:00
		;
};

subtest q (ensure_valid_time_to ()) => sub {
	act { service (max_time_period_days => 1)->ensure_valid_time_to (@_) }
		q (arguments)
		;

	it q (should throw an error when argument is missing)
		=> with_arguments => { time_from => 123, }
		=> throws         => [ required_argument => q (time_to) ]
		;

	it q (should throw an error when argument is provided but its value is `undef`)
		=> with_arguments => { time_from => 123, time_to => undef }
		=> throws         => [ required_argument => q (time_to) ]
		;

	it q (should return argument 'time_from' when it is before `time_to`)
		=> with_arguments => { time_from => 123, time_to => 0 }
		=> expect         => 123
		;

	it q (should return argument value when requested interval is shorter than maximum)
		=> with_arguments => { time_from => 123, time_to => 1_123 }
		=> expect         => 1_123
		;

	it q (should return truncated value when requested interval overflows maximum)
		=> with_arguments => { time_from => 123, time_to => 186_400 }
		=> expect         => 86_400 + 123
		;

	it q (should accept Time::Piece instances)
		=> with_arguments => {
			time_from => service_date (q (2016-08-10)),
			time_to   => service_date (q (2016-08-11)),
		}
		=> expect => 1470873600 # 2016-08-11 00:00:00
		;

	it q (should truncate Time::Piece interval when it overflows maximum)
		=> with_arguments => {
			time_from => service_date (q (2016-08-10)),
			time_to   => service_date (q (2016-08-20)),
		}
		=> expect => 1470873600 # 2016-08-11 00:00:00 (time_from + 1 day)
		;
};

had_no_warnings;
done_testing;
