
use v5.14;
use warnings;

use require::relative q (./test-helper.pl);

assume_operation q (cannot fetch CDR before it is imported)
	=> request_uri    => q (/api/v1/cdr/C7D28CDC5267584A35E0A229482F8DE58)
	=> expect_status  => & HTTP_OK
	=> expect_status => & HTTP_NOT_FOUND
	=> expect_data   => {
		error => {
			error_code => q (not_found),
			message    => q (CDR not found),
		}
	};

assume_operation q (imports new data)
	=> request_uri    => q (/api/v1/cdrs/import)
	=> request_method => q (POST)
	=> request_data   => {
		csv_data => <<'END_OF_DATA',
caller_id,recipient,call_date,end_time,duration,cost,reference,currency,type
441207000000,447786000000,24/08/2016,09:31:48,31,0.005,C7D28CDC5267584A35E0A229482F8DE58,GBP,2
442085000000,447825000000,24/08/2016,09:31:49,36,0.006,C6148519FB5DB32524A3661C4BE3EED15,GBP,1
441517000000,448456000000,09/08/2016,10:27:03,59,0.054,C6D387427A7C4E441C73749C81D6CA574,GBP,2
442076000000,448705000000,09/08/2016,10:27:30,125,0.114,C3C89CE665EAC7C0B2F7C61D3573DB85D,GBP,1
END_OF_DATA
	},
	=> expect_status  => & HTTP_OK
	=> expect_data    => {
		imported => 4,
	};

assume_operation q (can fetch CDR after it is imported)
	=> request_uri    => q (/api/v1/cdr/C7D28CDC5267584A35E0A229482F8DE58)
	=> expect_status  => & HTTP_OK
	=> expect_status => & HTTP_OK
	=> expect_data   => expect_superhash_of {
		reference => q (C7D28CDC5267584A35E0A229482F8DE58),
	};

assume_operation q (imports new data with some error CDRs)
	=> request_uri    => q (/api/v1/cdrs/import)
	=> request_method => q (POST)
	=> request_data   => {
		csv_data => <<'END_OF_DATA',
caller_id,recipient,call_date,end_time,duration,cost,reference,currency,type
441624000000,447885000000,22/08/2016,20:27:52,71,0.01,C7FDFB23120DFB1DBBAA2FE82AE56305F,GBP,1
447937000000,447809000000,23/08/2016,08:53:31,IamString,0.014,CEF2F4467EE16764D1361BDA42C45FA92,GBP,1
441245000000,447704000000,23/08/2016,08:52:58,57,0.009,CFCC9528DB3A69AC92D31CF4DFB9DDA30,GBP,1
END_OF_DATA
	},
	=> expect_status  => & HTTP_OK
	=> expect_data    => {
		imported => 2,
		failures => [
			q (CEF2F4467EE16764D1361BDA42C45FA92),
		],
	};

assume_operation q (can fetch valid CDR imported in batch with errors)
	=> request_uri    => q (/api/v1/cdr/CFCC9528DB3A69AC92D31CF4DFB9DDA30)
	=> expect_status  => & HTTP_OK
	=> expect_status => & HTTP_OK
	=> expect_data   => expect_superhash_of {
		reference => q (CFCC9528DB3A69AC92D31CF4DFB9DDA30),
	};

had_no_warnings;
done_testing;
