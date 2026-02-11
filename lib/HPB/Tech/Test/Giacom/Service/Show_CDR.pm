
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::Service::Show_CDR v1.0.0 {
	use Moo;

	use namespace::clean;

	BEGIN {
		extends q (HPB::Tech::Test::Giacom::Service);
	}

	sub execute {
		my ($self, %args) = @_;

		my $reference = $self->ensure_required_argument (reference => \ %args);

		return $self->format_cdr_record (
			$self->model->show_cdr (reference => $reference)
		);
	}

	1;
}
