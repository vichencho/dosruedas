create index wksp_wsdosrm.hao_torden_i5 on
    wksp_wsdosrm.hao_torden (
        orden_tcliente
    );


-- sqlcl_snapshot {"hash":"30c0b88d0b1fde8c6ec94265f0b0bb5763c9191a","type":"INDEX","name":"HAO_TORDEN_I5","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>HAO_TORDEN_I5</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>HAO_TORDEN</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDEN_TCLIENTE</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}