create index wksp_wsdosrm.hao_torden_status_idx on
    wksp_wsdosrm.hao_torden (
        orden_status
    );


-- sqlcl_snapshot {"hash":"4722aebcd2e2fe4b7f1b41b44114b7230ec1f39b","type":"INDEX","name":"HAO_TORDEN_STATUS_IDX","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>HAO_TORDEN_STATUS_IDX</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>HAO_TORDEN</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDEN_STATUS</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}