
use v5.14;
use strict;

use require::relative q (./test-helper.pl);

assume_operation q (returns CDR for caller with single CDR)
	=> request_uri    => q (/api/v1/cdr/caller/441216000000)
	=> request_method => q (POST)
	=> request_data   => {
		time_from => q (2016-08-10),
		time_to   => q (2016-08-20),
	}
	=> expect_status => & HTTP_OK
	=> expect_data   => [
		{
			# 441216000000,448000000000,16/08/2016,14:21:33,43,0,C5DA9724701EEBBA95CA2CC5617BA93E4,GBP,2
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
		}
	];

assume_operation q (returns all CDRs for caller with multiple CDRs)
	=> request_uri    => q (/api/v1/cdr/caller/442036000000)
	=> request_method => q (POST)
	=> request_data   => {
		time_from => q (2016-08-10),
		time_to   => q (2016-08-20),
	}
	=> expect_status => & HTTP_OK
	=> expect_data   => [
		{
			# 442036000000,448005000000,16/08/2016,14:00:47,3818,0,C7224B928F0FEEC98919B0139E6453BDC,GBP,1
			call_date     => q (2016-08-16),
			call_finished => q (2016-08-16 14:00:47),
			call_started  => q (2016-08-16 12:57:09),
			caller_id     => q (442036000000),
			cost          => q (0.000),
			currency      => q (GBP),
			duration      => 3818,
			recipient     => q (448005000000),
			reference     => q (C7224B928F0FEEC98919B0139E6453BDC),
			type          => 1,
		},
		{
			# 442036000000,44800833833,16/08/2016,14:00:47,244,0,C50B5A7BDB8D68B8512BB14A9D363CAA1,GBP,2
			call_date     => q (2016-08-16),
			call_finished => q (2016-08-16 14:00:47),
			call_started  => q (2016-08-16 13:56:43),
			caller_id     => q (442036000000),
			cost          => q (0.000),
			currency      => q (GBP),
			duration      => 244,
			recipient     => q (44800833833),
			reference     => q (C50B5A7BDB8D68B8512BB14A9D363CAA1),
			type          => 2,
		},
		{
			# 442036000000,448005000000,16/08/2016,14:32:48,693,0,C2BF812F9B32CD37164AB07C69A36111D,GBP,2
			call_date     => q (2016-08-16),
			call_finished => q (2016-08-16 14:32:48),
			call_started  => q (2016-08-16 14:21:15),
			caller_id     => q (442036000000),
			cost          => q (0.000),
			currency      => q (GBP),
			duration      => 693,
			recipient     => q (448005000000),
			reference     => q (C2BF812F9B32CD37164AB07C69A36111D),
			type          => 2,
		},
		{
			# 442036000000,448007000000,16/08/2016,14:33:32,64,0,CE9BABA57E4CA258BCF66B8FC2E206965,GBP,2
			call_date     => q (2016-08-16),
			call_finished => q (2016-08-16 14:33:32),
			call_started  => q (2016-08-16 14:32:28),
			caller_id     => q (442036000000),
			cost          => q (0.000),
			currency      => q (GBP),
			duration      => 64,
			recipient     => q (448007000000),
			reference     => q (CE9BABA57E4CA258BCF66B8FC2E206965),
			type          => 2,
		},
	];

assume_operation q (returns CDRs filtered by type)
	=> request_uri    => q (/api/v1/cdr/caller/442036000000)
	=> request_method => q (POST)
	=> request_data   => {
		time_from => q (2016-08-10),
		time_to   => q (2016-08-20),
		=> type      => 1,
	}
	=> expect_status => & HTTP_OK
	=> expect_data   => [
		{
			# 442036000000,448005000000,16/08/2016,14:00:47,3818,0,C7224B928F0FEEC98919B0139E6453BDC,GBP,1
			call_date     => q (2016-08-16),
			call_finished => q (2016-08-16 14:00:47),
			call_started  => q (2016-08-16 12:57:09),
			caller_id     => q (442036000000),
			cost          => q (0.000),
			currency      => q (GBP),
			duration      => 3818,
			recipient     => q (448005000000),
			reference     => q (C7224B928F0FEEC98919B0139E6453BDC),
			type          => 1,
		},
	];

assume_operation q (returns CDRs filtered by time range)
	=> request_uri    => q (/api/v1/cdr/caller/442036000000)
	=> request_method => q (POST)
	=> request_data   => {
		time_from => q (2016-08-10),
		time_to   => q (2016-08-14),
	}
	=> expect_status => & HTTP_OK
	=> expect_data   => [ ]
	;

had_no_warnings;
done_testing;

sub assume_show_caller_cdrs {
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
