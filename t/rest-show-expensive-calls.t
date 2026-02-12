
use v5.14;
use warnings;

use require::relative q (./test-helper.pl);

assume_operation q (returns empty array for caller with only free calls)
	=> request_uri    => q (/api/v1/cdr/caller/441216000000/expensive)
	=> request_method => q (POST)
	=> request_data   => {
		limit     => 10,
		time_from => q (2016-08-10),
		time_to   => q (2016-08-20),
	},
	=> expect_status  => & HTTP_OK
	=> expect_data    => [
	];

assume_operation q (returns expensive calls ordered by cost descending)
	=> request_uri    => q (/api/v1/cdr/caller/441734000000/expensive)
	=> request_method => q (POST)
	=> request_data   => {
		limit     => 10,
		time_from => q (2016-08-10),
		time_to   => q (2016-08-20),
	},
	=> expect_status  => & HTTP_OK
	=> expect_data    => [
		{
			# 441734000000,441734000000,10/08/2016,13:45:42,119,0.007,CFC787529A8A5194FE67786F3D0C3D3C9,GBP,2
			call_date     => q (2016-08-10),
			call_finished => q (2016-08-10 13:45:42),
			call_started  => q (2016-08-10 13:43:43),
			caller_id     => q (441734000000),
			cost          => q (0.007),
			currency      => q (GBP),
			duration      => 119,
			recipient     => q (441734000000),
			reference     => q (CFC787529A8A5194FE67786F3D0C3D3C9),
			type          => 2,
		},
		{
			# 441734000000,441734000000,10/08/2016,14:13:26,69,0.004,CE470F63CED59DB8645431A1F52370069,GBP,2
			call_date     => q (2016-08-10),
			call_finished => q (2016-08-10 14:13:26),
			call_started  => q (2016-08-10 14:12:17),
			caller_id     => q (441734000000),
			cost          => q (0.004),
			currency      => q (GBP),
			duration      => 69,
			recipient     => q (441734000000),
			reference     => q (CE470F63CED59DB8645431A1F52370069),
			type          => 2,
		}
	];

had_no_warnings;
done_testing;
