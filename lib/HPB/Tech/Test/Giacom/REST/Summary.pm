
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::REST::Summary v1.0.0 {
	use parent q (HPB::Tech::Test::Giacom::REST);

	use Dancer2 appname => q (HPB::Tech::Test::Giacom);

	use HPB::Tech::Test::Giacom::Service::Summary;

	use PerlX::Maybe qw (maybe);

	post q (/api/v1/summary) => sub {
		my $body = eval { decode_json (request->body) } // {};

		my $result = __PACKAGE__->execute_service (
			HPB::Tech::Test::Giacom::Service::Summary::,

			time_from => __PACKAGE__->decode_date_time ($body->{time_from}),
			time_to   => __PACKAGE__->decode_date_time ($body->{time_to}),
			maybe type => $body->{type},
		);

		return __PACKAGE__->handle_exception (exception => $@)
			unless $result
			;

		return __PACKAGE__->output_response (
			response => {
				count    => 0 + $result->[0]{count} // 0,
				duration => 0 + $result->[0]{duration} // 0,
			},
		);
	};

	1;
}
