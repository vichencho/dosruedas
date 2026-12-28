create index wksp_wsdosrm.hao_torden_i4 on
    wksp_wsdosrm.hao_torden (
        orden_tusuario
    );


-- sqlcl_snapshot {"hash":"72d1ad26a0ee872e138cb8706a9ff34ba43daf9f","type":"INDEX","name":"HAO_TORDEN_I4","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>HAO_TORDEN_I4</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>HAO_TORDEN</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDEN_TUSUARIO</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}