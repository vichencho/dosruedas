create index wksp_wsdosrm.dmm_torden_i5 on
    wksp_wsdosrm.dmm_torden (
        orden_tcliente
    );


-- sqlcl_snapshot {"hash":"05ef29389f5cd64ea664b1a23d0f7460a864b7a6","type":"INDEX","name":"DMM_TORDEN_I5","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DMM_TORDEN_I5</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DMM_TORDEN</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDEN_TCLIENTE</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}