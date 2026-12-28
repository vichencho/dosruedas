create index wksp_wsdosrm.dmm_tordendetalle_tcolor on
    wksp_wsdosrm.dmm_tordendetalle (
        ordendetalle_tcolor
    );


-- sqlcl_snapshot {"hash":"975f68921f62f3107aaca4edfcb073773a3ddc5d","type":"INDEX","name":"DMM_TORDENDETALLE_TCOLOR","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DMM_TORDENDETALLE_TCOLOR</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DMM_TORDENDETALLE</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDENDETALLE_TCOLOR</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}