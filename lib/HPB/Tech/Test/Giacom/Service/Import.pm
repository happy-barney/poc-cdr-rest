
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::Service::Import v1.0.0 {
	use Moo;

	use HPB::Tech::Test::Giacom::CSV::Reader;
	use HPB::Tech::Test::Giacom::CSV::Source::Data;

	use namespace::clean;

	BEGIN {
		extends q (HPB::Tech::Test::Giacom::Service);
	}

	sub execute {
		my ($self, %args) = @_;

		my $csv_data = $self->ensure_required_argument (csv_data => \ %args);

		$self->model->import_csv (
			HPB::Tech::Test::Giacom::CSV::Reader::->new (
				source => HPB::Tech::Test::Giacom::CSV::Source::Data::->new (
					data => $csv_data,
				),
			)
		);
	}

	1;
}
