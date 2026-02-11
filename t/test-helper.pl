
use v5.14;
use warnings;

use Carp::Always; # Must come before Test::YAFT as far as it replaces $SIG{WARN}

use Context::Singleton;
use HTTP::Request;
use HTTP::Status qw (:constants);
use JSON::MaybeXS;
use Path::Tiny;
use PerlX::Maybe qw (maybe);
use Plack::Test;
use Safe::Isa;
use Scalar::Util;
use Test::YAFT;
use Time::Piece;

use HPB::Tech::Test::Giacom::CSV::Reader;
use HPB::Tech::Test::Giacom::CSV::Source::File;
use HPB::Tech::Test::Giacom::Model;
use HPB::Tech::Test::Giacom::Model::DuckDB;

my $SINGLETON_MODEL              = q (singleton-model);
my $SINGLETON_SERVICE_CLASS      = q (singleton-service-class);
my $SINGLETON_TESTING_CONSTRAINT = q (singleton-testing-constraint);

sub fixture;
sub fixture_root;
sub model;
sub service;
sub test_root;

sub _deduce_undef {
	my ($singleton) = @_;

	return
		unless try_deduce $singleton
		;

	return deduce $singleton;
}

sub _default_service_class {
	_deduce_undef ($SINGLETON_SERVICE_CLASS)
		// die q (Service class not provided)
		;
}

sub app {
	state $app = do {
		require HPB::Tech::Test::Giacom;

		HPB::Tech::Test::Giacom::set (model => model);

		HPB::Tech::Test::Giacom::->to_app;
	};
}

sub arrange_model (&) {
	my ($code) = @_;

	arrange { $SINGLETON_MODEL => $code->() };
}

sub assume_constraint {
	my ($title, %args) = @_;

	my $constraint = $args{constraint}
		// _deduce_undef ($SINGLETON_TESTING_CONSTRAINT)
		// die q (No constraint specified and none found in context)
		;

	it $title
		=> got    { $constraint->check ($args{value}); }
		=> expect => $args{expect} // expect_true
		;
}

sub assume_operation {
	my ($title, %args) = @_;

	Test::YAFT::test_frame {
		my $test = Plack::Test::->create (app);
		my $request = $args{request} // do {
			my $method  = $args{request_method} // q (GET);
			my $request = HTTP::Request::->new ($method, $args{request_uri});

			if ($method eq q (POST)) {
				my $body = $args{request_body} // q ({});

				$body = JSON::MaybeXS::encode_json ($args{request_data})
					if exists $args{request_data}
					;

				$request->header (content_type => q (application/json));
				$request->content ($body);
			}

			$request;
		};

		my $response = $test->request ($request);

		# TODO: expectations: expect_http_response_status, expect_http_response_json_content
		subtest $title => sub {
			it q (should respond with http status)
				=> got    { $response->code }
				=> expect => $args{expect_status} // HTTP_OK
				;

			if (exists $args{expect_data}) {
				it q (should provide response data)
					=> got    { JSON::MaybeXS::decode_json ($response->content) }
					=> expect => $args{expect_data}
					;
			}
		};
	};
}

sub expect_service_datetime {
	state $strftime_format = q (%Y-%m-%d %H:%M:%S);
	state $expect_obj_isa  = expect_obj_isa (Time::Piece::);
	state $class           = Test::YAFT::test_deep_cmp (
		descend => sub {
			my ($self, $got) = @_;

			return
				unless $self->data->{is_instance} = $expect_obj_isa->descend ($got)
				;

			return Test::Deep::descend ($got->strftime ($strftime_format), $self->_val);
		},
		renderGot => sub {
			my ($self, $got) = @_;

			return $self->data->{is_instance}
				? $got->strftime ($strftime_format)
				: $self->_render_value ($got)
				;
		},
	);

	return $class->new (@_);
}

sub fixture {
	return fixture_root ()->child (@_);
}

sub fixture_root {
	return test_root->child (q (fixture));
}

sub assume_service {
	my ($title, %args) = @_;

	Test::YAFT::test_frame {
		my $service   = $args{service}   // service;
		my $arguments = $args{arguments} // [ ];

		it $title
			=> got    { $service->execute (@$arguments) }
			=> maybe expect => $args{expect}
			=> maybe throws => $args{throws}
			;
	};
}

sub model () {
	_deduce_undef ($SINGLETON_MODEL)
		// & model_duckdb_sample
		;
}

sub model_duckdb_sample {
	state $model = do {
		my $model = HPB::Tech::Test::Giacom::Model::DuckDB::->new (
			db_file      => Path::Tiny::->tempfile,
			parquet_file => Path::Tiny::->tempfile,
		);

		$model->import_csv (
			HPB::Tech::Test::Giacom::CSV::Reader::->new (
				source => HPB::Tech::Test::Giacom::CSV::Source::File::->new (
					path => fixture (q (sample.csv)),
				),
			)
		);

		$model;
	};
}

sub model_dummy {
	state $model = bless {}, HPB::Tech::Test::Giacom::Model::;
}

sub service {
	my (%args) = @_;

	my $class = (delete $args{class}) // _default_service_class;
	$args{model} //= model;

	return $class->new (%args);
}

sub service_date ($) {
	my ($string) = @_;

	return scalar Time::Piece::->gmtime (
		Time::Piece::->strptime ($string, q (%Y-%m-%d))
	);
}

sub service_datetime ($) {
	my ($string) = @_;

	return scalar Time::Piece::->gmtime (
		Time::Piece::->strptime ($string, q (%Y-%m-%d %H:%M:%S))
	);
}

sub test_root {
	return Path::Tiny::->new (__FILE__)->parent;
}

sub testing_service (&) {
	my ($code) = @_;

	proclaim $SINGLETON_SERVICE_CLASS => $code->();
}

sub testing_constraint (&) {
	my ($code) = @_;

	proclaim $SINGLETON_TESTING_CONSTRAINT => $code->();
}

1;
