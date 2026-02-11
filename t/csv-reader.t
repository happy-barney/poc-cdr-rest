
use v5.14;
use strict;

use require::relative q (./test-helper.pl);

sub build_reader;
sub assume_fixture_data;

assume_fixture_data q (reads records from fixture `sample.csv`)
	=> reader => build_reader (file => fixture (q (sample.csv)))
	;

assume_fixture_data q (reads records from fixture `sample.zip`)
	=> reader => build_reader (zip => fixture (q (sample.zip)))
	;

had_no_warnings;
done_testing;

sub assume_reader;
sub assume_fixture_data {
	my ($title, %args) = @_;

	Test::YAFT::test_frame {
		assume_reader $title,
			=> reader => $args{reader}
			=> expect => [
				{
					call_date     => 1471305600, # 16/08/2016
					call_finished => 1471305600 + 51693,
					call_started  => 1471305600 + 51693 - 43,
					caller_id     => q (441216000000),
					cost          => 0,
					currency      => q (GBP),
					duration      => 43,
					end_time      => 51693, # 14:21:33
					recipient     => q (448000000000),
					reference     => q (C5DA9724701EEBBA95CA2CC5617BA93E4),
					type          => 2,
				},
				{
					call_date     => 1471305600, # 16/08/2016
					call_finished => 1471305600 + 50447,
					call_started  => 1471305600 + 50447 - 244,
					caller_id     => q (442036000000),
					cost          => 0,
					currency      => q (GBP),
					duration      => 244,
					end_time      => 50447, # 14:00:47
					recipient     => q (44800833833),
					reference     => q (C50B5A7BDB8D68B8512BB14A9D363CAA1),
					type          => 2,
				},
				expect_superhash ({ reference => q (C7224B928F0FEEC98919B0139E6453BDC) }),
				expect_superhash ({ reference => q (CF3154CFA82653893CA1D77A6627C94B5) }),
				expect_superhash ({ reference => q (CE9BABA57E4CA258BCF66B8FC2E206965) }),
				expect_superhash ({ reference => q (C0FAAB1E6424B20D1625FEAAD5936053E) }),
				expect_superhash ({ reference => q (C639033F0752A937D951A6A2E33EB6910) }),
				expect_superhash ({ reference => q (C448A51ECB014E5B2D9D96620E2F2397E) }),
				expect_superhash ({ reference => q (C6C4EC9A8C4847E8AD1B1D6CD02491E79) }),
				expect_superhash ({ reference => q (C2BF812F9B32CD37164AB07C69A36111D) }),
				{
					call_date     => 1470787200, # 10/08/2016
					call_finished => 1470787200 + 42119,
					call_started  => 1470787200 + 42119 - 92,
					caller_id     => q (441910000000),
					cost          => 0.006,
					currency      => q (GBP),
					duration      => 92,
					end_time      => 42119, # 11:41:59
					recipient     => q (441734000000),
					reference     => q (C417F63E019F412D9D1FD616893F91DA4),
					type          => 2,
				},
				expect_superhash ({ reference => q (C3809A00920A3FE178C5A001E1F4298E4) }),
				expect_superhash ({ reference => q (C06D0C3047D1D00E12086503F3D513E44) }),
				expect_superhash ({ reference => q (CFC787529A8A5194FE67786F3D0C3D3C9) }),
				expect_superhash ({ reference => q (CCF8F8F060F408B896C09D953FB1B31FE) }),
				expect_superhash ({ reference => q (CE470F63CED59DB8645431A1F52370069) }),
				expect_superhash ({ reference => q (C70AD61477498B24B5BCE721315EEC8A1) }),
				expect_superhash ({ reference => q (C0035FB9A8AC47E0507CD0C45ECEBC895) }),
				expect_superhash ({ reference => q (CF1104BCC550B2BD9E95E0BB05E6C60A8) }),
				expect_superhash ({ reference => q (CC1E37EA5EF7D438ECA6B6091BEDC90D9) }),
				expect_superhash ({ reference => q (C93FA627F6835DDD992840A4840664643) }),
				expect_superhash ({ reference => q (CE3B8D290F5EAB77A65E877D958766B93) }),
				expect_superhash ({ reference => q (C4FCA10A1A7BFB2DD9B73C2020EEE2AAB) }),
			];
	};
}

sub assume_reader {
	my ($title, %args) = @_;

	my $reader = $args{reader};
	my $expect = $args{expect};

	Test::YAFT::test_frame {
		subtest $title => sub {
			act { $reader->next_record };

			my $counter = 0;
			for my $expectation (@$expect) {
				$counter ++;

				it qq (should read record no. $counter)
					=> expect => $expectation
					;
			}

			it q (should read all records)
				=> expect => undef
				;
		};
	};
}

sub build_source {
	my ($type, $init) = @_;

	require HPB::Tech::Test::Giacom::CSV::Reader;
	require HPB::Tech::Test::Giacom::CSV::Source::Data;
	require HPB::Tech::Test::Giacom::CSV::Source::File;
	require HPB::Tech::Test::Giacom::CSV::Source::Zip::File;

	state $dispatch_map = {
		data => { data => HPB::Tech::Test::Giacom::CSV::Source::Data:: },
		file => { path => HPB::Tech::Test::Giacom::CSV::Source::File:: },
		zip  => { path => HPB::Tech::Test::Giacom::CSV::Source::Zip::File:: },
	};

	my ($arg, $class) = %{ $dispatch_map->{$type} };

	return $class->new ($arg => $init);
}

sub build_reader {
	return HPB::Tech::Test::Giacom::CSV::Reader::->new (
		source => build_source (@_),
	);
}

