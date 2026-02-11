
use v5.14;
use strict;

use require::relative q (./test-helper.pl);

use HPB::Tech::Test::Giacom::Service::Summary;

testing_service { HPB::Tech::Test::Giacom::Service::Summary:: };

sub assume_show_summary;

assume_show_summary q (throws an error when `time_from` is missing)
	=> time_to   => 0
	=> throws    => [ required_argument => q (time_from) ]
	;

assume_show_summary q (throws an error when `time_to` is missing)
	=> time_from => 0
	=> throws    => [ required_argument => q (time_to) ]
	;

assume_show_summary q (returns "empty" data when `time_from` > `time_to`)
	=> time_from => 100
	=> time_to   => 10
	=> expect    => {
		count    => 0,
		duration => 0,
	};

assume_show_summary q (returns "empty" data when there is no CDR in given time range)
	=> time_from => service_date (q (2040-01-01))
	=> time_to   => service_date (q (2040-01-02))
	=> expect    => {
		count    => 0,
		duration => 0,
	};

assume_show_summary q (returns summary for all test data)
	=> time_from => service_date (q (2016-08-10))
	=> time_to   => service_date (q (2016-08-20))
	=> expect    => {
		count    => 23,
		duration => 8908,
	};

assume_show_summary q (returns partial summary filtered by type)
	=> time_from => service_date (q (2016-08-10))
	=> time_to   => service_date (q (2016-08-20))
	=> type      => 1,
	=> expect    => {
		count    => 5,
		duration => 4251,
	};

assume_show_summary q (returns partial summary filtered by time range)
	=> time_from => service_date (q (2016-08-10))
	=> time_to   => service_date (q (2016-08-17))
	=> expect    => {
		count    => 16,
		duration => 8546,
	};

had_no_warnings;
done_testing;

sub assume_show_summary {
	my ($title, %args) = @_;

	my $throws = delete $args{throws};
	my $expect = delete $args{expect};

	Test::YAFT::test_frame {
		assume_service $title
			=> arguments => [ %args ]
			=> maybe expect => $expect
			=> maybe throws => $throws
			;
	};
}
