create index wksp_wsdosrm.dmm_torden_status_idx on
    wksp_wsdosrm.dmm_torden (
        orden_status
    );


-- sqlcl_snapshot {"hash":"ee6282947e459099cdc0e100742b9cb13477c359","type":"INDEX","name":"DMM_TORDEN_STATUS_IDX","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DMM_TORDEN_STATUS_IDX</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DMM_TORDEN</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDEN_STATUS</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}