
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::REST v1.0.0 {

	use HTTP::Status qw (:constants);
	use JSON::MaybeXS qw (encode_json);
	use PerlX::Maybe qw (maybe);
	use Time::Piece;

	use Dancer2 appname => q (HPB::Tech::Test::Giacom);

	use namespace::clean;

	sub _decode_exception {
		my ($self, $exception) = @_;

		return
			unless Ref::Util::is_plain_arrayref ($exception)
			;

		return @$exception;
	}

	sub _strptime {
		my ($self, $string, $format) = @_;

		return eval { scalar Time::Piece::->strptime ($string, $format) };
	}

	sub decode_date_time {
		my ($self, $string) = @_;

		return
			unless defined $string
			;

		return $self->_strptime ($string, q (%Y-%m-%d %H:%M:%S))
			if $string =~ qr (^....-..-.. ..:..:..$)
			;

		return $self->_strptime ($string, q (%Y-%m-%dT%H:%M:%S))
			if $string =~ qr (^....-..-..T..:..:..$)
			;

		return $self->_strptime ($string, q (%Y-%m-%d))
			if $string =~ qr (^....-..-..$)
			;

		return;
	}

	sub encode_date {
		my ($self, $date_time) = @_;

		return $date_time->strftime (q (%Y-%m-%d));
	}

	sub encode_date_time {
		my ($self, $date_time) = @_;

		return $date_time->strftime (q (%Y-%m-%d %H:%M:%S));
	}

	sub execute_service {
		my ($self, $class, @arguments) = @_;

		my $service = $class->new (model => setting (q (model)));

		return eval { [ $service->execute (@arguments) ] };
	}

	sub format_cdr_record {
		my ($self, $record) = @_;

		return +{
			call_date     => $self->encode_date ($record->{call_date}),
			call_finished => $self->encode_date_time ($record->{call_finished}),
			call_started  => $self->encode_date_time ($record->{call_started}),
			caller_id     => $record->{caller_id},
			cost          => $record->{cost},
			currency      => $record->{currency},
			duration      => $record->{duration},
			recipient     => $record->{recipient},
			reference     => $record->{reference},
			type          => $record->{type},
		};
	}

	sub handle_exception {
		my ($self, %args) = @_;

		my ($exception, @parameters) = $self->_decode_exception ($args{exception});

		return $self->opps
			unless defined $exception
			;

		return $self->output_error_required_argument (@parameters)
			if $exception eq q (required_argument)
			;

		return $self->oops;
	}

	sub oops {
		my ($self) = @_;

		return $self->output_error (
			status     => HTTP_INTERNAL_SERVER_ERROR,
			error_code => q (oops),
			message    => q (Oops, something bad happen),
		)
	}

	sub output_error {
		my ($self, %args) = @_;

		$self->output_response (
			status => $args{status},
			response => {
				error   => {
					maybe error_code => $args{error_code},
					maybe message    => $args{message},
					maybe parameters => $args{parameters},
				},
			}
		);
	}

	sub output_error_required_argument {
		my ($self, @parameters) = @_;

		$self->output_error (
			status => HTTP_BAD_REQUEST,
			error_code => q (required_argument),
			message    => q (Missing required argument),
			parameters => \ @parameters,
		);
	}

	sub output_not_found {
		my ($self, %args) = @_;

		$self->output_error (
			status     => HTTP_NOT_FOUND,
			error_code => q (not_found),
			message    => $args{message},
		);
	}

	sub output_response {
		my ($self, %args) = @_;

		status $args{status} // HTTP_OK;
		encode_json ($args{response});
	}

	__PACKAGE__;
}
