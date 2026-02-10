
use v5.14;
use strict;

use require::relative q (../test-helper.pl);

sub assume_fixture_source {
	my ($title, %args) = @_;

	my $source = $args{source};

	Test::YAFT::test_frame {
		it q (should provide header line)
			=> got    { $source->next_line }
			=> expect => qq (caller_id,recipient,call_date,end_time,duration,cost,reference,currency,type\n)
			;

		it q (should provide first data-line)
			=> got    { $source->next_line }
			=> expect => qq (441216000000,448000000000,16/08/2016,14:21:33,43,0,C5DA9724701EEBBA95CA2CC5617BA93E4,GBP,2\n)
			;

		my $lines = 2;
		$lines++
			while defined $source->next_line
			;

		it q (should read 24 lines (from fixture))
			=> got    => $lines
			=> expect => 24
			;
	};
}

1;
