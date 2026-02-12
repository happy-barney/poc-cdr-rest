
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::REST::Show_CDR v1.0.0 {
	use parent q (HPB::Tech::Test::Giacom::REST);

	use Dancer2 appname => q (HPB::Tech::Test::Giacom);

	use HPB::Tech::Test::Giacom::Service::Show_CDR;

	get q (/api/v1/cdr/:reference) => sub {
		my $reference = route_parameters->get (q (reference));

		my $result = __PACKAGE__->execute_service (
			HPB::Tech::Test::Giacom::Service::Show_CDR::,
			reference => $reference,
		);

		return __PACKAGE__->handle_exception (exception => $@)
			unless $result
			;

		return __PACKAGE__->output_not_found (message => q (CDR not found))
			unless $result->[0]
			;

		return __PACKAGE__->output_response (
			response => __PACKAGE__->format_cdr_record ($result->[0]),
		);
	};

	1;
}
