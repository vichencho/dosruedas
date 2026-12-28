create index wksp_wsdosrm.dmm_torden_i3 on
    wksp_wsdosrm.dmm_torden (
        orden_tclasemov
    );


-- sqlcl_snapshot {"hash":"3d52c470482d632b1e3a4c233ff87694d9ca3695","type":"INDEX","name":"DMM_TORDEN_I3","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DMM_TORDEN_I3</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DMM_TORDEN</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDEN_TCLASEMOV</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}