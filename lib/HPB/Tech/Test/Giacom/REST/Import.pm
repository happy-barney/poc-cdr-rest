
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::REST::Import v1.0.0 {
	use parent q (HPB::Tech::Test::Giacom::REST);

	use Dancer2 appname => q (HPB::Tech::Test::Giacom);

	use HPB::Tech::Test::Giacom::Service::Import;

	post q (/api/v1/cdrs/import) => sub {
		my $body = eval { decode_json (request->body) } // {};

		my $result = __PACKAGE__->execute_service (
			HPB::Tech::Test::Giacom::Service::Import::,

			csv_data => $body->{csv_data},
		);

		return __PACKAGE__->handle_exception (exception => $@)
			unless $result
			;

		return __PACKAGE__->output_response (
			response => $result->[0],
		);
	};

	1;
}
