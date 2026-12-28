create index wksp_wsdosrm.hao_tordendetalle_tsede on
    wksp_wsdosrm.hao_tordendetalle (
        ordendetalle_tsede
    );


-- sqlcl_snapshot {"hash":"93757b4ae26a2d972e9a400b11529b86dcc3895a","type":"INDEX","name":"HAO_TORDENDETALLE_TSEDE","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>HAO_TORDENDETALLE_TSEDE</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>HAO_TORDENDETALLE</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDENDETALLE_TSEDE</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}