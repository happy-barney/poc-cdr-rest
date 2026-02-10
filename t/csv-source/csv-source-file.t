
use v5.14;
use strict;

use require::relative q (./test-helper.pl);

use HPB::Tech::Test::Giacom::CSV::Source::File;

assume_fixture_source q (Source::Data reading fixture data)
	=> source => HPB::Tech::Test::Giacom::CSV::Source::File::->new (
		path => fixture (q (sample.csv)),
	);

had_no_warnings;
done_testing;
