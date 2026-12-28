create index wksp_wsdosrm.hao_tordendetalle_tcolor on
    wksp_wsdosrm.hao_tordendetalle (
        ordendetalle_tcolor
    );


-- sqlcl_snapshot {"hash":"d0bed779b7d088aafd1a8696f829ca3680b594a3","type":"INDEX","name":"HAO_TORDENDETALLE_TCOLOR","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>HAO_TORDENDETALLE_TCOLOR</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>HAO_TORDENDETALLE</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDENDETALLE_TCOLOR</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}