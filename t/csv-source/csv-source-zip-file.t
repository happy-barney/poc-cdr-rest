
use v5.14;
use strict;

use require::relative q (./test-helper.pl);

use HPB::Tech::Test::Giacom::CSV::Source::Zip::File;

assume_fixture_source q (Source::Data reading fixture data)
	=> source => HPB::Tech::Test::Giacom::CSV::Source::Zip::File::->new (
		path => fixture (q (sample.zip)),
	);

had_no_warnings;
done_testing;
