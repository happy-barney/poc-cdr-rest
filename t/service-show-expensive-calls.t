
use v5.14;
use strict;

use require::relative q (./test-helper.pl);

use HPB::Tech::Test::Giacom::Service::Show_Expensive_Calls;

testing_service { HPB::Tech::Test::Giacom::Service::Show_Expensive_Calls:: };

sub assume_show_expensive_calls;

assume_show_expensive_calls q (throws an error when `caller_id` is missing)
	=> limit     => 10
	=> time_from => 0
	=> time_to   => 0
	=> throws    => [ required_argument => q (caller_id) ]
	;

assume_show_expensive_calls q (throws an error when `limit` is missing)
	=> caller_id => q (441205000000)
	=> time_from => 0
	=> time_to   => 0
	=> throws    => [ required_argument => q (limit) ]
	;

assume_show_expensive_calls q (throws an error when `time_from` is missing)
	=> caller_id => q (441205000000)
	=> limit     => 10
	=> time_to   => 0
	=> throws    => [ required_argument => q (time_from) ]
	;

assume_show_expensive_calls q (throws an error when `time_to` is missing)
	=> caller_id => q (441205000000)
	=> limit     => 10
	=> time_from => 0
	=> throws    => [ required_argument => q (time_to) ]
	;

assume_show_expensive_calls q (returns empty array when `time_from` == `time_to`)
	=> caller_id => q (441205000000)
	=> limit     => 10
	=> time_from => 0
	=> time_to   => 0
	=> expect    => [ ]
	;

assume_show_expensive_calls q (returns empty array when there are no CDRs in given time range)
	=> caller_id => q (441205000000)
	=> limit     => 10
	=> time_from => service_date (q (2040-01-01))
	=> time_to   => service_date (q (2040-01-02))
	=> expect    => [ ]
	;

assume_show_expensive_calls q (returns empty array for unknown caller)
	=> caller_id => q (999999999999)
	=> limit     => 10
	=> time_from => service_date (q (2016-08-10))
	=> time_to   => service_date (q (2016-08-20))
	=> expect    => [ ]
	;

assume_show_expensive_calls q (returns empty array for caller with only free calls)
	=> caller_id => q (441216000000)
	=> limit     => 10
	=> time_from => service_date (q (2016-08-10))
	=> time_to   => service_date (q (2016-08-20))
	=> expect    => [ ]
	;

assume_show_expensive_calls q (returns expensive calls ordered by cost descending)
	=> caller_id => q (441734000000)
	=> limit     => 10
	=> time_from => service_date (q (2016-08-10))
	=> time_to   => service_date (q (2016-08-20))
	=> expect    => [
		{
			# 441734000000,441734000000,10/08/2016,13:45:42,119,0.007,CFC787529A8A5194FE67786F3D0C3D3C9,GBP,2
			call_date     => expect_service_datetime (q (2016-08-10 00:00:00)),
			call_finished => expect_service_datetime (q (2016-08-10 13:45:42)),
			call_started  => expect_service_datetime (q (2016-08-10 13:43:43)),
			caller_id     => q (441734000000),
			cost          => 0.007,
			currency      => q (GBP),
			duration      => 119,
			recipient     => q (441734000000),
			reference     => q (CFC787529A8A5194FE67786F3D0C3D3C9),
			type          => 2,
		},
		{
			# 441734000000,441734000000,10/08/2016,14:13:26,69,0.004,CE470F63CED59DB8645431A1F52370069,GBP,2
			call_date     => expect_service_datetime (q (2016-08-10 00:00:00)),
			call_finished => expect_service_datetime (q (2016-08-10 14:13:26)),
			call_started  => expect_service_datetime (q (2016-08-10 14:12:17)),
			caller_id     => q (441734000000),
			cost          => 0.004,
			currency      => q (GBP),
			duration      => 69,
			recipient     => q (441734000000),
			reference     => q (CE470F63CED59DB8645431A1F52370069),
			type          => 2,
		}
	];

assume_show_expensive_calls q (respects limit parameter)
	=> caller_id => q (441734000000)
	=> limit     => 1
	=> time_from => service_date (q (2016-08-10))
	=> time_to   => service_date (q (2016-08-20))
	=> expect    => [
		{
			# 441734000000,441734000000,10/08/2016,13:45:42,119,0.007,CFC787529A8A5194FE67786F3D0C3D3C9,GBP,2
			call_date     => expect_service_datetime (q (2016-08-10 00:00:00)),
			call_finished => expect_service_datetime (q (2016-08-10 13:45:42)),
			call_started  => expect_service_datetime (q (2016-08-10 13:43:43)),
			caller_id     => q (441734000000),
			cost          => 0.007,
			currency      => q (GBP),
			duration      => 119,
			recipient     => q (441734000000),
			reference     => q (CFC787529A8A5194FE67786F3D0C3D3C9),
			type          => 2,
		},
	];

assume_show_expensive_calls q (filters by type)
	=> caller_id => q (441734000000)
	=> limit     => 10
	=> time_from => service_date (q (2016-08-10))
	=> time_to   => service_date (q (2016-08-20))
	=> type      => 1
	=> expect    => [
	];

had_no_warnings;
done_testing;

sub assume_show_expensive_calls {
	my ($title, %args) = @_;

	my $service = delete $args{service};
	my $throws  = delete $args{throws};
	my $expect  = delete $args{expect};

	Test::YAFT::test_frame {
		assume_service $title
			=> arguments => [ %args ]
			=> maybe service => $service
			=> maybe expect  => $expect
			=> maybe throws  => $throws
			;
	};
}
