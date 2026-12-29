select
    invoice_number,
    impounded_date,
    released_date
from {{ ref('cln_vcpd__impound_invoice') }}
where released_date < impounded_date
