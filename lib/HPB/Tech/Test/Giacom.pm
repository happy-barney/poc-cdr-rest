
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom v1.0.0 {
	use Dancer2;

	use HPB::Tech::Test::Giacom::REST::Show_CDR;
	use HPB::Tech::Test::Giacom::REST::Summary;
	use HPB::Tech::Test::Giacom::REST::Show_Expensive_Calls;
	use HPB::Tech::Test::Giacom::REST::Show_Caller_CDRs;
	use HPB::Tech::Test::Giacom::REST::Import;

	hook before => sub {
		content_type q (application/json);
	};

	1;
}
